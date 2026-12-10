import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Budget>> watchAll() => _db
      .select(_db.budgets)
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            Budget(
              id: r.id,
              category: r.category,
              currency: r.currency,
              month: r.month,
              limitMinor: r.limitMinor,
            ),
        ],
      );

  @override
  Future<void> save(Budget b) => _db
      .into(_db.budgets)
      .insert(
        BudgetsCompanion.insert(
          category: b.category,
          currency: b.currency,
          month: b.month,
          limitMinor: b.limitMinor,
        ),
        onConflict: DoUpdate(
          (_) => BudgetsCompanion(limitMinor: Value(b.limitMinor)),
          target: [
            _db.budgets.category,
            _db.budgets.currency,
            _db.budgets.month,
          ],
        ),
      );

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.budgets)..where((t) => t.id.equals(id))).go();
}
