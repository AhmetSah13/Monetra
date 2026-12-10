import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../../../core/finance_exception.dart';
import '../domain/goal.dart';
import '../domain/goal_repository.dart';

class DriftGoalRepository implements GoalRepository {
  DriftGoalRepository(this._db);
  final AppDatabase _db;

  static const _sql = '''
    SELECT g.*, COALESCE((SELECT SUM(c.amount_minor) FROM contributions c
      WHERE c.goal_id = g.id), 0) AS saved FROM goals g ORDER BY g.id''';

  @override
  Stream<List<Goal>> watchAll() => _db
      .customSelect(_sql, readsFrom: {_db.goals, _db.contributions})
      .watch()
      .map(
        (rows) => rows.map((row) {
          final g = _db.goals.map(row.data);
          return Goal(
            id: g.id,
            name: g.name,
            currency: g.currency,
            targetMinor: g.targetMinor,
            targetDate: g.targetDate,
            savedMinor: row.read<int>('saved'),
          );
        }).toList(),
      );

  @override
  Future<int> save(Goal g) async {
    if (g.id == 0) {
      return _db
          .into(_db.goals)
          .insert(
            GoalsCompanion.insert(
              name: g.name,
              currency: g.currency,
              targetMinor: g.targetMinor,
              targetDate: Value(g.targetDate),
            ),
          );
    }
    await (_db.update(_db.goals)..where((t) => t.id.equals(g.id))).write(
      GoalsCompanion(
        name: Value(g.name),
        targetMinor: Value(g.targetMinor),
        targetDate: Value(g.targetDate),
      ),
    );
    return g.id;
  }

  @override
  Future<void> contribute(int goalId, int deltaMinor) =>
      _db.transaction(() async {
        final sum = _db.contributions.amountMinor.sum();
        final row =
            await (_db.selectOnly(_db.contributions)
                  ..addColumns([sum])
                  ..where(_db.contributions.goalId.equals(goalId)))
                .getSingle();
        if (deltaMinor == 0 || (row.read(sum) ?? 0) + deltaMinor < 0) {
          throw const FinanceException(FinanceError.overdraw);
        }
        await _db
            .into(_db.contributions)
            .insert(
              ContributionsCompanion.insert(
                goalId: goalId,
                amountMinor: deltaMinor,
                date: DateTime.now(),
              ),
            );
      });

  @override
  Future<void> delete(int id) => _db.transaction(() async {
    await (_db.delete(
      _db.contributions,
    )..where((t) => t.goalId.equals(id))).go();
    await (_db.delete(_db.goals)..where((t) => t.id.equals(id))).go();
  });
}
