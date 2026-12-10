import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../../../core/finance_exception.dart';
import '../../transactions/domain/transaction_repository.dart';
import '../../transactions/domain/txn.dart';
import '../domain/recurring.dart';

class DriftRecurringRepository implements RecurringRepository {
  DriftRecurringRepository(this._db, this._txns);
  final AppDatabase _db;
  final TransactionRepository _txns;

  @override
  Stream<List<RecurringRule>> watchAll() => _db
      .select(_db.recurringRules)
      .watch()
      .map(
        (rows) =>
            rows.map(_toDomain).toList()
              ..sort((a, b) => a.nextDate.compareTo(b.nextDate)),
      );

  @override
  Future<void> save(RecurringRule r) => _db
      .into(_db.recurringRules)
      .insertOnConflictUpdate(
        RecurringRulesCompanion(
          id: r.id == 0 ? const Value.absent() : Value(r.id),
          name: Value(r.name),
          accountId: Value(r.accountId),
          amountMinor: Value(r.amountMinor),
          category: Value(r.category),
          frequency: Value(r.frequency),
          startDate: Value(r.startDate),
          nextIndex: Value(r.nextIndex),
          subscription: Value(r.subscription),
          remind: Value(r.remind),
          active: Value(r.active),
        ),
      );

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.recurringRules)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> setActive(int id, DateTime now, {required bool active}) =>
      _db.transaction(() async {
        var rule = await _find(id);
        if (rule == null) return;
        if (active) {
          final today = DateTime(now.year, now.month, now.day);
          while (rule!.nextDate.isBefore(today)) {
            rule = rule.copyWith(nextIndex: rule.nextIndex + 1);
          }
        }
        await save(rule.copyWith(active: active));
      });

  @override
  Future<int> recordDue(DateTime now) async {
    final ids = [
      for (final r in await _db.select(_db.recurringRules).get()) r.id,
    ];
    var count = 0;
    for (final id in ids) {
      try {
        // Ledger rows and the advanced index commit together or not at all.
        count += await _db.transaction(() => _record(id, now));
      } on FinanceException {
        // The account is archived: the rule stays due.
      }
    }
    return count;
  }

  Future<int> _record(int id, DateTime now) async {
    // Read inside the transaction, so overlapping calls cannot both record.
    final rule = await _find(id);
    if (rule == null || !rule.active) return 0;
    final account = await (_db.select(
      _db.accounts,
    )..where((t) => t.id.equals(rule.accountId))).getSingle();
    var next = rule;
    while (next.isDue(now)) {
      await _txns.save(
        Txn(
          accountId: rule.accountId,
          type: rule.category.isIncome ? TxnType.income : TxnType.expense,
          amountMinor: rule.amountMinor,
          currency: account.currency,
          category: rule.category,
          note: rule.name,
          date: next.nextDate,
        ),
      );
      next = next.copyWith(nextIndex: next.nextIndex + 1);
    }
    if (next.nextIndex != rule.nextIndex) await save(next);
    return next.nextIndex - rule.nextIndex;
  }

  Future<RecurringRule?> _find(int id) async {
    final row = await (_db.select(
      _db.recurringRules,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  RecurringRule _toDomain(RecurringRow r) => RecurringRule(
    id: r.id,
    name: r.name,
    accountId: r.accountId,
    amountMinor: r.amountMinor,
    category: r.category,
    frequency: r.frequency,
    startDate: r.startDate,
    nextIndex: r.nextIndex,
    subscription: r.subscription,
    remind: r.remind,
    active: r.active,
  );
}
