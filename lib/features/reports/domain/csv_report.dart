import '../../../core/labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../rates/domain/rates.dart' show dayKey;
import '../../transactions/domain/txn.dart';

/// Amounts use a dot and no grouping so that any spreadsheet can read them.
String _amount(int minor) =>
    '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';

String _cell(String value) {
  // A leading formula character would run as a formula in a spreadsheet.
  final safe = value.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$value" : value;
  return safe.contains(RegExp('[",\r\n]'))
      ? '"${safe.replaceAll('"', '""')}"'
      : safe;
}

/// The full history, newest first, in original amounts and currencies.
String buildCsv(
  Iterable<Txn> txns,
  Map<int, String> accountNames,
  AppLocalizations l,
) {
  final rows = [
    [
      l.date,
      l.type,
      l.amount,
      l.currency,
      l.category,
      l.account,
      l.note,
      l.transferId,
    ],
    for (final t in txns)
      [
        dayKey(t.date),
        switch (t.type) {
          TxnType.income => l.income,
          TxnType.expense => l.expense,
          TxnType.transferOut => l.transferOut,
          TxnType.transferIn => l.transferIn,
        },
        _amount(t.amountMinor),
        t.currency.code,
        t.category?.label(l) ?? '',
        accountNames[t.accountId] ?? '',
        t.note,
        '${t.transferId ?? ''}',
      ],
  ];
  // The byte-order mark makes Excel read Turkish characters as UTF-8.
  return '﻿${rows.map((r) => '${r.map(_cell).join(',')}\r\n').join()}';
}
