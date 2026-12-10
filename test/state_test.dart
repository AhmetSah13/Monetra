import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:monetra/core/database.dart';
import 'package:monetra/core/finance_exception.dart';
import 'package:monetra/core/money.dart';
import 'package:monetra/features/accounts/data/drift_account_repository.dart';
import 'package:monetra/features/accounts/domain/account.dart';
import 'package:monetra/features/rates/data/frankfurter_api.dart';
import 'package:monetra/features/rates/data/rate_repository.dart';
import 'package:monetra/features/rates/presentation/rates_cubit.dart';
import 'package:monetra/features/recurring/data/drift_recurring_repository.dart';
import 'package:monetra/features/recurring/domain/recurring.dart';
import 'package:monetra/features/transactions/data/drift_transaction_repository.dart';
import 'package:monetra/features/transactions/domain/transaction_repository.dart';
import 'package:monetra/features/transactions/domain/txn.dart';
import 'package:monetra/features/transactions/presentation/transactions_bloc.dart';

class _MockTransactions extends Mock implements TransactionRepository {}

class _MockApi extends Mock implements FrankfurterApi {}

final _expense = Txn(
  accountId: 1,
  type: TxnType.expense,
  amountMinor: 1250,
  currency: Currency.lira,
  category: TxnCategory.groceries,
  date: DateTime(2026, 12, 1),
);

void main() {
  setUpAll(() => registerFallbackValue(_expense));

  group('TransactionsBloc', () {
    late _MockTransactions repository;
    setUp(() => repository = _MockTransactions());

    blocTest<TransactionsBloc, TransactionsState>(
      'loads the ledger',
      setUp: () =>
          when(repository.watchAll).thenAnswer((_) => Stream.value([_expense])),
      build: () => TransactionsBloc(repository),
      act: (bloc) => bloc.add(const TransactionsStarted()),
      expect: () => [
        TransactionsState(loading: false, all: [_expense]),
      ],
    );

    Future<void> transfer() => repository.transfer(
      fromId: 1,
      toId: 2,
      amountMinor: 500,
      date: DateTime(2026, 12, 1),
      note: 'move',
    );
    final submitted = TransferSubmitted(
      fromId: 1,
      toId: 2,
      amountMinor: 500,
      date: DateTime(2026, 12, 1),
      note: 'move',
    );
    blocTest<TransactionsBloc, TransactionsState>(
      'passes a transfer on unchanged and reports success',
      setUp: () => when(transfer).thenAnswer((_) async {}),
      build: () => TransactionsBloc(repository),
      act: (bloc) => bloc.add(submitted),
      expect: () => [
        isA<TransactionsState>().having(
          (s) => s.feedback,
          'feedback',
          isA<TxnSaved>(),
        ),
      ],
      verify: (_) => verify(transfer).called(1),
    );
    blocTest<TransactionsBloc, TransactionsState>(
      'reports a rejected transfer',
      setUp: () =>
          when(transfer)
              .thenThrow(const FinanceException(FinanceError.insufficient)),
      build: () => TransactionsBloc(repository),
      act: (bloc) => bloc.add(submitted),
      expect: () => [
        isA<TransactionsState>().having(
          (s) => s.feedback,
          'feedback',
          isA<TxnFailed>().having(
            (f) => f.error.error,
            'error',
            FinanceError.insufficient,
          ),
        ),
      ],
    );
  });

  group('with a database', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    group('exchange rate cache', () {
      late _MockApi api;
      const latest = LatestRates(
        date: '2026-12-04',
        rates: {'TRY': 50.0, 'USD': 1.25},
      );
      setUp(() => api = _MockApi());

      test('cached rates survive a failed refresh', () async {
        var online = true;
        when(api.latest).thenAnswer(
          (_) async => online ? latest : throw TimeoutException('offline'),
        );
        Future<RatesState> refreshed() async {
          // A new cubit and repository, as after restarting the app.
          final cubit = RatesCubit(RateRepository(db, api));
          await cubit.refresh(Currency.lira);
          if (cubit.state.table.isEmpty) {
            await cubit.stream.firstWhere((s) => !s.table.isEmpty);
          }
          await cubit.close();
          return cubit.state;
        }

        expect((await refreshed()).failed, isFalse);
        online = false;
        final state = await refreshed();
        expect(state.failed, isTrue);
        expect(
          state.table.latest(Currency.usd, Currency.lira)!.convert(100),
          4000,
        );
      });

      test('history is requested once and then read from the cache', () async {
        registerFallbackValue(DateTime(2026));
        when(() => api.series(any(), any())).thenAnswer(
          (_) async => const RateSeries(
            rates: {
              '2026-12-04': {'TRY': 50.0, 'USD': 1.25},
            },
          ),
        );
        final account = await DriftAccountRepository(db).save(
          const Account(
            name: 'Dollars',
            type: AccountType.bank,
            currency: Currency.usd,
          ),
        );
        // A Sunday, so Friday's rate is the one needed.
        await DriftTransactionRepository(db).save(
          _expense.copyWith(
            accountId: account,
            currency: Currency.usd,
            date: DateTime(2026, 12, 6),
          ),
        );
        await RateRepository(db, api).fillHistory(Currency.lira);
        // A new instance remembers nothing but what the database holds.
        await RateRepository(db, api).fillHistory(Currency.lira);
        verify(() => api.series(DateTime(2026, 11, 27), DateTime(2026, 12, 4)))
            .called(1);
        verifyNoMoreInteractions(api);
      });
    });

    test(
      'a failed catch-up records nothing, and retrying has no duplicates',
      () async {
        final accounts = DriftAccountRepository(db);
        final real = DriftTransactionRepository(db);
        final bank = await accounts.save(
          const Account(
            name: 'Bank',
            type: AccountType.bank,
            currency: Currency.lira,
          ),
        );
        await DriftRecurringRepository(db, real).save(
          RecurringRule(
            name: 'Rent',
            accountId: bank,
            amountMinor: 1000,
            category: TxnCategory.housing,
            frequency: Frequency.monthly,
            startDate: DateTime(2026, 2, 1),
          ),
        );
        // Writes the first occurrence, then fails on the second.
        final failing = _MockTransactions();
        var calls = 0;
        when(() => failing.save(any())).thenAnswer((i) async {
          if (++calls == 2) throw StateError('disk full');
          await real.save(i.positionalArguments.single as Txn);
        });
        final now = DateTime(2026, 4, 1, 8);
        await expectLater(
          DriftRecurringRepository(db, failing).recordDue(now),
          throwsStateError,
        );
        expect(calls, 2);
        expect(await real.watchAll().first, isEmpty);

        expect(await DriftRecurringRepository(db, real).recordDue(now), 3);
        expect(await DriftRecurringRepository(db, real).recordDue(now), 0);
        expect((await accounts.watchAll().first).single.balanceMinor, -3000);
      },
    );
  });
}
