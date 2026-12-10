import 'account.dart';

abstract interface class AccountRepository {
  Stream<List<Account>> watchAll();

  /// Inserts when the id is 0, otherwise updates. Currency is fixed once created.
  Future<int> save(Account account);
  Future<void> setArchived(int id, {required bool archived});
}
