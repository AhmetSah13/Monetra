import '../features/accounts/domain/account.dart';
import '../features/accounts/domain/account_repository.dart';
import '../features/budgets/domain/budget.dart';
import '../features/budgets/domain/budget_repository.dart';
import '../features/goals/domain/goal.dart';
import '../features/goals/domain/goal_repository.dart';
import '../features/transactions/domain/transaction_repository.dart';
import '../features/transactions/domain/txn.dart';
import 'database.dart';
import 'money.dart';

/// Replaces all local data with a fixed, fully synthetic data set.
class DemoData {
  DemoData(this._db, this._accounts, this._txns, this._budgets, this._goals);
  final AppDatabase _db;
  final AccountRepository _accounts;
  final TransactionRepository _txns;
  final BudgetRepository _budgets;
  final GoalRepository _goals;

  Future<void> load() => _db.transaction(() async {
    await _db.eraseAll();
    const lira = Currency.lira;
    final now = DateTime.now();

    Future<int> account(String name, AccountType type, Currency c, int open) =>
        _accounts.save(
          Account(name: name, type: type, currency: c, openingMinor: open),
        );
    final bank = await account('Everyday', AccountType.bank, lira, 1850000);
    final cash = await account('Wallet', AccountType.cash, lira, 620000);
    final savings = await account(
      'Rainy day',
      AccountType.savings,
      lira,
      4000000,
    );
    final dollars = await account(
      'Dollar stash',
      AccountType.savings,
      Currency.usd,
      125000,
    );

    Future<void> add(
      int accountId,
      TxnCategory category,
      int minor,
      DateTime date,
      String note, [
      Currency currency = lira,
    ]) async {
      if (date.isAfter(now)) return;
      await _txns.save(
        Txn(
          accountId: accountId,
          type: category.isIncome ? TxnType.income : TxnType.expense,
          amountMinor: minor,
          currency: currency,
          category: category,
          note: note,
          date: date,
        ),
      );
    }

    for (var ago = 5; ago >= 0; ago--) {
      DateTime day(int d) => DateTime(now.year, now.month - ago, d);
      // Deterministic month-to-month variation.
      int vary(int base) => base + base * ((ago * 7) % 5 - 2) ~/ 12;
      await add(bank, TxnCategory.salary, 6800000, day(1), 'Monthly salary');
      await add(bank, TxnCategory.housing, 2200000, day(2), 'Rent');
      await add(
        bank,
        TxnCategory.utilities,
        vary(285000),
        day(3),
        'Electricity and internet',
      );
      await add(
        bank,
        TxnCategory.groceries,
        vary(412550),
        day(4),
        'Weekly groceries',
      );
      await add(cash, TxnCategory.transport, 75000, day(5), 'Transit card');
      await add(
        bank,
        TxnCategory.dining,
        vary(184000),
        day(7),
        'Dinner with friends',
      );
      await add(
        bank,
        TxnCategory.entertainment,
        vary(142000),
        day(8),
        'Concert and cinema',
      );
      await add(
        bank,
        TxnCategory.shopping,
        vary(365000),
        day(9),
        'Winter jacket',
      );
      await add(
        bank,
        TxnCategory.freelance,
        vary(950000),
        day(10),
        'Landing page project',
      );
      await add(bank, TxnCategory.health, vary(98000), day(13), 'Pharmacy');
      await add(
        bank,
        TxnCategory.groceries,
        vary(387025),
        day(16),
        'Market run',
      );
      await add(bank, TxnCategory.education, 129900, day(19), 'Online course');
      await add(
        bank,
        TxnCategory.dining,
        vary(96500),
        day(23),
        'Coffee and lunch',
      );
      await add(
        dollars,
        TxnCategory.investment,
        vary(6400),
        day(6),
        'Dividends',
        Currency.usd,
      );
      if (!day(6).isAfter(now)) {
        await _txns.transfer(
          fromId: bank,
          toId: savings,
          amountMinor: 750000,
          date: day(6),
          note: 'Monthly saving',
        );
      }
    }

    for (final (category, limit) in const [
      (TxnCategory.groceries, 900000),
      (TxnCategory.dining, 250000),
      (TxnCategory.shopping, 300000),
      (TxnCategory.entertainment, 180000),
    ]) {
      await _budgets.save(
        Budget(
          category: category,
          currency: lira,
          month: monthKey(now),
          limitMinor: limit,
        ),
      );
    }
    for (final (name, target, saved, months) in const [
      ('Japan trip', 12000000, 4650000, 9),
      ('New laptop', 6500000, 5200000, 3),
      ('Emergency fund', 20000000, 3800000, null),
    ]) {
      final id = await _goals.save(
        Goal(
          name: name,
          currency: lira,
          targetMinor: target,
          targetDate: months == null
              ? null
              : DateTime(now.year, now.month + months),
        ),
      );
      await _goals.contribute(id, saved);
    }
  });
}
