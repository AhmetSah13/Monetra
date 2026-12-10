import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../../../core/finance_exception.dart';
import '../../../core/money.dart';
import '../domain/transaction_repository.dart';
import '../domain/txn.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Txn>> watchAll() =>
      (_db.select(_db.transactions)..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.id),
          ]))
          .watch()
          .map((rows) => rows.map(_toDomain).toList());

  @override
  Future<void> save(Txn txn) => _db.transaction(() async {
    _checkAmount(txn.amountMinor);
    if (txn.type.isTransfer) {
      throw const FinanceException(FinanceError.transferEdit);
    }
    if (txn.category?.isIncome != (txn.type == TxnType.income)) {
      throw const FinanceException(FinanceError.categoryType);
    }
    final (account, _) = await _activeAccount(txn.accountId);
    if (account.currency != txn.currency) {
      throw const FinanceException(FinanceError.currencyMismatch);
    }
    if (txn.id == 0) {
      await _db.into(_db.transactions).insert(_toCompanion(txn));
      return;
    }
    final original = await (_db.select(
      _db.transactions,
    )..where((t) => t.id.equals(txn.id))).getSingleOrNull();
    if (original == null) {
      throw const FinanceException(FinanceError.txnMissing);
    }
    if (original.type.isTransfer) {
      throw const FinanceException(FinanceError.transferEdit);
    }
    await _activeAccount(original.accountId);
    await (_db.update(
      _db.transactions,
    )..where((t) => t.id.equals(txn.id))).write(_toCompanion(txn));
  });

  @override
  Future<void> transfer({
    required int fromId,
    required int toId,
    required int amountMinor,
    required DateTime date,
    String note = '',
  }) => _db.transaction(() async {
    _checkAmount(amountMinor);
    if (fromId == toId) {
      throw const FinanceException(FinanceError.sameAccount);
    }
    final (from, balance) = await _activeAccount(fromId);
    final (to, _) = await _activeAccount(toId);
    if (from.currency != to.currency) {
      throw const FinanceException(FinanceError.transferCurrency);
    }
    if (balance < amountMinor) {
      throw FinanceException(FinanceError.insufficient, from.name);
    }
    final out = Txn(
      accountId: fromId,
      type: TxnType.transferOut,
      amountMinor: amountMinor,
      currency: from.currency,
      note: note,
      date: date,
    );
    // The outgoing leg's id doubles as the shared transfer id.
    final id = await _db.into(_db.transactions).insert(_toCompanion(out));
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(transferId: Value(id)),
    );
    await _db
        .into(_db.transactions)
        .insert(
          _toCompanion(
            out.copyWith(
              accountId: toId,
              type: TxnType.transferIn,
              transferId: id,
            ),
          ),
        );
  });

  @override
  Future<List<Txn>> delete(Txn txn) => _db.transaction(() async {
    final query = _db.delete(_db.transactions)
      ..where(
        (t) => txn.transferId == null
            ? t.id.equals(txn.id)
            : t.transferId.equals(txn.transferId!),
      );
    final removed = (await query.goAndReturn()).map(_toDomain).toList();
    // Throwing rolls the delete back when any affected account is archived.
    for (final leg in removed) {
      await _activeAccount(leg.accountId);
    }
    return removed;
  });

  @override
  Future<void> restore(List<Txn> txns) => _db.transaction(() async {
    for (final txn in txns) {
      await _activeAccount(txn.accountId);
      await _db.into(_db.transactions).insert(_toCompanion(txn));
    }
  });

  void _checkAmount(int minor) {
    if (minor <= 0 || minor > maxAmountMinor) {
      throw const FinanceException(FinanceError.amount);
    }
  }

  Future<(AccountRow, int)> _activeAccount(int id) async {
    final found = await _db.accountsWithBalance(id: id).getSingleOrNull();
    if (found == null) {
      throw const FinanceException(FinanceError.accountMissing);
    }
    if (found.$1.archived) {
      throw const FinanceException(FinanceError.archived);
    }
    return found;
  }

  TransactionsCompanion _toCompanion(Txn t) => TransactionsCompanion(
    id: t.id == 0 ? const Value.absent() : Value(t.id),
    accountId: Value(t.accountId),
    type: Value(t.type),
    amountMinor: Value(t.amountMinor),
    currency: Value(t.currency),
    category: Value(t.category),
    note: Value(t.note),
    date: Value(t.date),
    transferId: Value(t.transferId),
  );

  Txn _toDomain(TransactionRow r) => Txn(
    id: r.id,
    accountId: r.accountId,
    type: r.type,
    amountMinor: r.amountMinor,
    currency: r.currency,
    category: r.category,
    note: r.note,
    date: r.date,
    transferId: r.transferId,
  );
}
