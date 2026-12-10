import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monetra/core/database.dart';
import 'package:monetra/core/demo_data.dart';
import 'package:monetra/core/finance_exception.dart';
import 'package:monetra/core/money.dart';
import 'package:monetra/features/accounts/data/drift_account_repository.dart';
import 'package:monetra/features/accounts/domain/account.dart';
import 'package:monetra/features/analytics/domain/summary.dart';
import 'package:monetra/features/budgets/data/drift_budget_repository.dart';
import 'package:monetra/features/budgets/domain/budget.dart';
import 'package:monetra/features/goals/data/drift_goal_repository.dart';
import 'package:monetra/features/goals/domain/goal.dart';
import 'package:monetra/features/transactions/data/drift_transaction_repository.dart';
import 'package:monetra/features/transactions/domain/txn.dart';

void main() {
  group('money', () {
    test('parses common notations exactly', () {
      expect(parseMinor('12'), 1200);
      expect(parseMinor('12,5'), 1250);
      expect(parseMinor('0.29'), 29);
      expect(parseMinor('1.234,56'), 123456);
      expect(parseMinor('1,234.56'), 123456);
      expect(parseMinor('1.234'), 123400);
      expect(parseMinor('0', allowZero: true), 0);
    });
    test('rejects invalid input', () {
      for (final s in [
        '',
        '0',
        '-5',
        'abc',
        '1.2.3',
        '12,345,6',
        '1.23,45',
        '1.234.56',
        '9999999999',
      ]) {
        expect(parseMinor(s), isNull, reason: s);
      }
    });
    test('formats by locale', () {
      expect(formatMinor(123456), '1.234,56');
      expect(formatMinor(-5, locale: 'en_US'), '−0.05');
    });
  });

  group('ledger', () {
    late AppDatabase db;
    late DriftAccountRepository accounts;
    late DriftTransactionRepository txns;
    late int bank, cash, usd;
    final date = DateTime(2026, 5, 10);

    Future<Map<int, int>> balances() async => {
      for (final a in await accounts.watchAll().first) a.id: a.balanceMinor,
    };
    Txn expense(int minor) => Txn(
      accountId: bank,
      type: TxnType.expense,
      amountMinor: minor,
      currency: Currency.lira,
      category: TxnCategory.dining,
      date: date,
    );

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      accounts = DriftAccountRepository(db);
      txns = DriftTransactionRepository(db);
      Account make(String n, Currency c, int o) => Account(
        name: n,
        type: AccountType.bank,
        currency: c,
        openingMinor: o,
      );
      bank = await accounts.save(make('Bank', Currency.lira, 10000));
      cash = await accounts.save(make('Cash', Currency.lira, 500));
      usd = await accounts.save(make('USD', Currency.usd, 700));
    });
    tearDown(() => db.close());

    test('transfer moves money without income or expense', () async {
      await txns.transfer(
        fromId: bank,
        toId: cash,
        amountMinor: 2500,
        date: date,
      );
      expect(await balances(), {bank: 7500, cash: 3000, usd: 700});
      final summary = MonthSummary.of(
        await txns.watchAll().first,
        Currency.lira,
        date,
      );
      expect((summary.incomeMinor, summary.expenseMinor), (0, 0));
    });

    test(
      'deleting a transfer removes both legs and undo restores them',
      () async {
        await txns.transfer(
          fromId: bank,
          toId: cash,
          amountMinor: 2500,
          date: date,
        );
        final legs = await txns.watchAll().first;
        final removed = await txns.delete(legs.first);
        expect(await balances(), {bank: 10000, cash: 500, usd: 700});
        await txns.restore(removed);
        expect(await balances(), {bank: 7500, cash: 3000, usd: 700});
      },
    );

    test('invalid transfers write nothing', () async {
      for (final (from, to, amount) in [
        (bank, usd, 100),
        (bank, bank, 100),
        (bank, cash, 10001),
        (bank, cash, 0),
      ]) {
        await expectLater(
          txns.transfer(
            fromId: from,
            toId: to,
            amountMinor: amount,
            date: date,
          ),
          throwsA(isA<FinanceException>()),
        );
      }
      expect(await txns.watchAll().first, isEmpty);
    });

    test('editing an expense adjusts the balance', () async {
      await txns.save(expense(1000));
      final saved = (await txns.watchAll().first).single;
      await txns.save(saved.copyWith(amountMinor: 400));
      expect((await balances())[bank], 9600);
    });

    test('archived accounts keep history and reject changes', () async {
      await txns.save(expense(1000));
      await accounts.setArchived(bank, archived: true);
      final saved = (await txns.watchAll().first).single;
      await expectLater(txns.delete(saved), throwsA(isA<FinanceException>()));
      await expectLater(
        txns.save(expense(1)),
        throwsA(isA<FinanceException>()),
      );
      expect(await txns.watchAll().first, [saved]);
    });

    test('totals never mix currencies', () async {
      expect(totalsByCurrency(await accounts.watchAll().first), {
        Currency.lira: 10500,
        Currency.usd: 700,
      });
    });

    test(
      'goal contributions leave balances alone and cannot go negative',
      () async {
        final goals = DriftGoalRepository(db);
        final id = await goals.save(
          const Goal(name: 'Trip', currency: Currency.lira, targetMinor: 9000),
        );
        await goals.contribute(id, 3000);
        await expectLater(
          goals.contribute(id, -3001),
          throwsA(isA<FinanceException>()),
        );
        expect((await goals.watchAll().first).single.savedMinor, 3000);
        expect((await balances())[bank], 10000);
      },
    );

    test('demo data loads and can be reloaded', () async {
      final budgets = DriftBudgetRepository(db);
      final demo = DemoData(
        db,
        accounts,
        txns,
        budgets,
        DriftGoalRepository(db),
      );
      await demo.load();
      final first = (await txns.watchAll().first).length;
      await demo.load();
      expect((await txns.watchAll().first).length, first);
      expect((await budgets.watchAll().first).length, 4);
    });

    test('saving a budget twice replaces its limit', () async {
      final budgets = DriftBudgetRepository(db);
      const b = Budget(
        category: TxnCategory.dining,
        currency: Currency.lira,
        month: 202605,
        limitMinor: 100,
      );
      await budgets.save(b);
      await budgets.save(b.copyWith(limitMinor: 900));
      expect((await budgets.watchAll().first).single.limitMinor, 900);
    });

    test('budget counts only matching expenses', () async {
      const budget = Budget(
        category: TxnCategory.dining,
        currency: Currency.lira,
        month: 202605,
        limitMinor: 1000,
      );
      final p = BudgetProgress.of(budget, [
        expense(700),
        expense(500),
        expense(999).copyWith(category: TxnCategory.health),
        expense(999).copyWith(currency: Currency.usd),
        expense(999).copyWith(date: DateTime(2026, 4, 30)),
      ]);
      expect((p.spentMinor, p.remainingMinor, p.isOver), (1200, -200, true));
    });
  });
}
