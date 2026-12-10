import 'budget.dart';

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchAll();

  /// Creates or replaces the limit for the same category, currency and month.
  Future<void> save(Budget budget);
  Future<void> delete(int id);
}
