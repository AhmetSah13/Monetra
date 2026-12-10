import 'package:intl/intl.dart';

/// Supported currencies. All use two decimal places, so one minor
/// unit is 1/100 of the major unit.
enum Currency {
  lira('TRY', '₺'),
  usd('USD', r'$'),
  eur('EUR', '€'),
  gbp('GBP', '£');

  const Currency(this.code, this.symbol);
  final String code;
  final String symbol;

  static Currency fromCode(String code) =>
      values.firstWhere((c) => c.code == code);
}

/// Upper bound per entry (999,999,999.99); keeps sums far from int overflow.
const maxAmountMinor = 99999999999;

final _groupedAmount = RegExp(
  r'^(\d{1,3}(?:\.\d{3})+|\d{1,3}(?:,\d{3})+|\d+)(?:([.,])(\d{1,2}))?$',
);

/// Parses user input into minor units without ever using floating point.
///
/// Accepts `1234,5`, `1.234,56` and `1,234.56`. A separator followed by exactly
/// three digits is grouping. Returns null for anything malformed or too large.
int? parseMinor(String input, {bool allowZero = false}) {
  final match = _groupedAmount.firstMatch(input.trim());
  if (match == null) return null;
  final whole = match[1]!;
  final separator = match[2];
  // The same symbol cannot be both the grouping and the decimal separator.
  if (separator != null && whole.contains(separator)) return null;
  final digits =
      whole.replaceAll(RegExp('[.,]'), '') + (match[3] ?? '').padRight(2, '0');
  final value = int.tryParse(digits);
  if (value == null || value > maxAmountMinor) return null;
  if (value == 0 && !allowZero) return null;
  return value;
}

String formatMinor(int minor, {String? locale = 'tr_TR'}) {
  final abs = minor.abs();
  final grouped = NumberFormat('#,##0', locale);
  return '${minor < 0 ? '−' : ''}${grouped.format(abs ~/ 100)}'
      '${grouped.symbols.DECIMAL_SEP}${(abs % 100).toString().padLeft(2, '0')}';
}
