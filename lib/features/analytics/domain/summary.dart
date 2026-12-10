import '../../../core/money.dart';
import '../../budgets/domain/budget.dart';
import '../../transactions/domain/txn.dart';

/// Income and expenses of one month in one currency. Transfers are excluded.
class MonthSummary {
  const MonthSummary(this.month, this.incomeMinor, this.expenseMinor);

  factory MonthSummary.of(Iterable<Txn> txns, Currency currency, DateTime m) {
    var income = 0, expense = 0;
    for (final t in txns) {
      if (t.currency != currency || monthKey(t.date) != monthKey(m)) continue;
      if (t.type == TxnType.income) income += t.amountMinor;
      if (t.type == TxnType.expense) expense += t.amountMinor;
    }
    return MonthSummary(DateTime(m.year, m.month), income, expense);
  }

  final DateTime month;
  final int incomeMinor;
  final int expenseMinor;
  int get netMinor => incomeMinor - expenseMinor;
}

/// Oldest first, ending with the month of [now].
List<MonthSummary> monthlyTrend(
  Iterable<Txn> txns,
  Currency currency,
  DateTime now,
  int months,
) => [
  for (var i = months - 1; i >= 0; i--)
    MonthSummary.of(txns, currency, DateTime(now.year, now.month - i)),
];

/// Expenses per category, largest first.
List<MapEntry<TxnCategory, int>> spendingByCategory(
  Iterable<Txn> txns,
  Currency currency, {
  required DateTime from,
  required DateTime until,
}) {
  final totals = <TxnCategory, int>{};
  for (final t in txns) {
    if (t.type != TxnType.expense || t.currency != currency) continue;
    if (t.date.isBefore(from) || !t.date.isBefore(until)) continue;
    final category = t.category ?? TxnCategory.otherExpense;
    totals[category] = (totals[category] ?? 0) + t.amountMinor;
  }
  return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}
