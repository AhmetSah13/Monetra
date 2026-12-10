import 'txn.dart';

abstract interface class TransactionRepository {
  /// Newest first. Both legs of a transfer are included.
  Stream<List<Txn>> watchAll();

  /// Inserts (id 0) or updates an income or expense.
  Future<void> save(Txn txn);

  /// Writes both legs of a same-currency transfer atomically.
  Future<void> transfer({
    required int fromId,
    required int toId,
    required int amountMinor,
    required DateTime date,
    String note = '',
  });

  /// Deletes the transaction (both legs for transfers); returns what was removed.
  Future<List<Txn>> delete(Txn txn);
  Future<void> restore(List<Txn> txns);
}
