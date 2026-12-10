import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../../../core/money.dart';
import '../../transactions/domain/txn.dart';
import '../domain/rates.dart';
import 'frankfurter_api.dart';

/// Frankfurter rates cached in the local database for offline use.
class RateRepository {
  RateRepository(this._db, this._api);
  final AppDatabase _db;
  final FrankfurterApi _api;

  /// Days already requested, so unpublished days are not requested repeatedly.
  final _requested = <String>{};

  Stream<RateTable> watch() => _db
      .select(_db.exchangeRates)
      .watch()
      .map((rows) => RateTable(rows.map((r) => (r.day, r.currency, r.rate))));

  Future<void> refreshLatest() async {
    final latest = await _api.latest();
    await _store({latest.date: latest.rates});
    _requested.clear();
  }

  /// Fetches missing rates for the dates of transactions that are not already
  /// in the [reporting] currency. One request per calendar year.
  Future<void> fillHistory(Currency reporting) async {
    final t = _db.transactions;
    final query = _db.selectOnly(t, distinct: true)
      ..addColumns([t.date])
      ..where(
        t.currency.equals(reporting.code).not() &
            t.type.isInValues(const [TxnType.income, TxnType.expense]),
      );
    final cached = {
      for (final r in await _db.select(_db.exchangeRates).get()) r.day,
    };
    final gaps = <int, List<DateTime>>{};
    for (final row in await query.get()) {
      final day = _lastWeekday(row.read(t.date)!);
      if (!cached.contains(dayKey(day)) && _requested.add(dayKey(day))) {
        (gaps[day.year] ??= []).add(day);
      }
    }
    for (final days in gaps.values) {
      days.sort();
      final first = days.first;
      // Start a week early so that a holiday still finds its previous rate.
      final series = await _api.series(
        DateTime(first.year, first.month, first.day - 7),
        days.last,
      );
      await _store(series.rates);
    }
  }

  DateTime _lastWeekday(DateTime d) => DateTime(
    d.year,
    d.month,
    d.day - (d.weekday - DateTime.friday).clamp(0, 2),
  );

  Future<void> _store(Map<String, Map<String, double>> days) =>
      _db.batch((batch) {
        batch.insertAllOnConflictUpdate(_db.exchangeRates, [
          for (final MapEntry(key: day, value: rates) in days.entries)
            for (final c in Currency.values)
              if (rates[c.code] case final rate?)
                ExchangeRatesCompanion.insert(
                  day: day,
                  currency: c,
                  // The shortest text of a parsed double is the published text.
                  rate: rate.toString(),
                ),
        ]);
      });
}
