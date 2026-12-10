import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../domain/account.dart';
import '../domain/account_repository.dart';

class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Account>> watchAll() => _db.accountsWithBalance().watch().map(
    (rows) => [
      for (final (r, balance) in rows)
        Account(
          id: r.id,
          name: r.name,
          type: r.type,
          currency: r.currency,
          openingMinor: r.openingMinor,
          balanceMinor: balance,
          archived: r.archived,
        ),
    ],
  );

  @override
  Future<int> save(Account a) async {
    if (a.id == 0) {
      return _db
          .into(_db.accounts)
          .insert(
            AccountsCompanion.insert(
              name: a.name,
              type: a.type,
              currency: a.currency,
              openingMinor: a.openingMinor,
            ),
          );
    }
    await (_db.update(_db.accounts)..where((t) => t.id.equals(a.id))).write(
      AccountsCompanion(
        name: Value(a.name),
        type: Value(a.type),
        openingMinor: Value(a.openingMinor),
      ),
    );
    return a.id;
  }

  @override
  Future<void> setArchived(int id, {required bool archived}) =>
      (_db.update(_db.accounts)..where((t) => t.id.equals(id))).write(
        AccountsCompanion(archived: Value(archived)),
      );
}
