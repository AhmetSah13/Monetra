import 'goal.dart';

abstract interface class GoalRepository {
  Stream<List<Goal>> watchAll();
  Future<int> save(Goal goal);

  /// Positive adds to the goal, negative withdraws; savings cannot go below zero.
  Future<void> contribute(int goalId, int deltaMinor);
  Future<void> delete(int id);
}
