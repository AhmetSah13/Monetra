import 'dart:collection';

import '../../../core/money.dart';
import '../../transactions/domain/txn.dart';

/// Rates are held as integers scaled by 10^12, so no floating point is used.
const _scale = 12;
final _rateText = RegExp(r'^\d{1,9}(?:\.\d{1,12})?$');

/// A historical rate may be at most this old; ECB publishes no rates on
/// weekends and holidays, so a few days' gap is normal.
const _maxHistoryGapDays = 7;

/// A current rate older than this is reported as stale.
const _staleAfterDays = 4;

BigInt? _parseRate(String text) {
  if (!_rateText.hasMatch(text)) return null;
  final [whole, ...rest] = text.split('.');
  final value = BigInt.parse(
    whole + (rest.firstOrNull ?? '').padRight(_scale, '0'),
  );
  return value > BigInt.zero ? value : null;
}

/// Division rounded half away from zero, e.g. 0.5 → 1 and -0.5 → -1.
BigInt _divideRounded(BigInt n, BigInt d) {
  final q = (n.abs() * BigInt.two + d) ~/ (d * BigInt.two);
  return n.isNegative ? -q : q;
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// The rate between two different currencies on one published day.
class ExchangeRate {
  const ExchangeRate._(this.day, this._from, this._to);
  final DateTime day;
  final BigInt _from;
  final BigInt _to;

  /// Converts minor units once, rounding half away from zero. All supported
  /// currencies have two decimals, so minor units convert directly.
  int convert(int minor) =>
      _divideRounded(BigInt.from(minor) * _to, _from).toInt();

  /// The rate in ten-thousandths, for display.
  int get tenThousandths =>
      _divideRounded(_to * BigInt.from(10000), _from).toInt();

  bool isStale(DateTime now) =>
      DateTime.utc(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime.utc(day.year, day.month, day.day)).inDays >
      _staleAfterDays;
}

/// All cached rates. Each is the number of currency units per one euro, so any
/// pair is a ratio of two rates from the same day.
class RateTable {
  RateTable(Iterable<(String day, Currency currency, String rate)> rows) {
    for (final (day, currency, text) in rows) {
      final rate = _parseRate(text);
      if (rate == null) continue;
      (_days[day] ??= {Currency.eur: BigInt.from(10).pow(_scale)})[currency] =
          rate;
    }
  }
  final _days = SplayTreeMap<String, Map<Currency, BigInt>>();

  bool get isEmpty => _days.isEmpty;
  bool hasDay(String day) => _days.containsKey(day);

  ExchangeRate? latest(Currency from, Currency to) =>
      _find(from, to, _days.lastKey(), null);

  /// The last published rate on or before [date], or null when none is known.
  ExchangeRate? on(DateTime date, Currency from, Currency to) {
    final next = dayKey(DateTime(date.year, date.month, date.day + 1));
    final oldest = dayKey(
      DateTime(date.year, date.month, date.day - _maxHistoryGapDays),
    );
    return _find(from, to, _days.lastKeyBefore(next), oldest);
  }

  ExchangeRate? _find(Currency from, Currency to, String? day, String? oldest) {
    for (var d = day; d != null; d = _days.lastKeyBefore(d)) {
      if (oldest != null && d.compareTo(oldest) < 0) return null;
      final (f, t) = (_days[d]![from], _days[d]![to]);
      if (f != null && t != null) {
        return ExchangeRate._(DateTime.parse(d), f, t);
      }
    }
    return null;
  }
}

/// Balances of all currencies at the latest known rates.
class BalanceEstimate {
  BalanceEstimate._(this.minor, this.day, this.stale, this.missing);

  factory BalanceEstimate.of(
    Map<Currency, int> totals,
    Currency target,
    RateTable rates,
    DateTime now,
  ) {
    var sum = 0;
    DateTime? day;
    var stale = false;
    final missing = <Currency>[];
    for (final MapEntry(key: currency, value: minor) in totals.entries) {
      if (currency == target) {
        sum += minor;
        continue;
      }
      final rate = rates.latest(currency, target);
      if (rate == null) {
        missing.add(currency);
        continue;
      }
      sum += rate.convert(minor);
      stale |= rate.isStale(now);
      if (day == null || rate.day.isBefore(day)) day = rate.day;
    }
    return BalanceEstimate._(sum, day, stale, missing);
  }

  /// Excludes [missing] currencies.
  final int minor;

  /// Oldest rate day used; null when no foreign balance could be converted.
  final DateTime? day;
  final bool stale;
  final List<Currency> missing;
}

/// Income and expenses of all currencies, each converted at its own date.
class ConvertedFlow {
  ConvertedFlow._(
    this.incomeMinor,
    this.expenseMinor,
    this.excluded,
    this.hasForeign,
  );

  factory ConvertedFlow.of(
    Iterable<Txn> txns,
    Currency target,
    RateTable rates, {
    required DateTime from,
    required DateTime until,
  }) {
    var income = 0, expense = 0, excluded = 0;
    var foreign = false;
    for (final t in txns) {
      if (t.type.isTransfer) continue;
      if (t.date.isBefore(from) || !t.date.isBefore(until)) continue;
      var minor = t.amountMinor;
      if (t.currency != target) {
        foreign = true;
        final rate = rates.on(t.date, t.currency, target);
        if (rate == null) {
          excluded++;
          continue;
        }
        minor = rate.convert(minor);
      }
      if (t.type == TxnType.income) {
        income += minor;
      } else {
        expense += minor;
      }
    }
    return ConvertedFlow._(income, expense, excluded, foreign);
  }

  final int incomeMinor;
  final int expenseMinor;

  /// Transactions left out because no rate is known for their date.
  final int excluded;
  final bool hasForeign;
}
