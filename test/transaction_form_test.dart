import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:monetra/core/money.dart';
import 'package:monetra/features/accounts/domain/account.dart';
import 'package:monetra/features/accounts/domain/account_repository.dart';
import 'package:monetra/features/accounts/presentation/accounts_cubit.dart';
import 'package:monetra/features/settings/domain/app_preferences.dart';
import 'package:monetra/features/settings/presentation/settings_cubit.dart';
import 'package:monetra/features/transactions/domain/transaction_repository.dart';
import 'package:monetra/features/transactions/domain/txn.dart';
import 'package:monetra/features/transactions/presentation/transaction_form.dart';
import 'package:monetra/features/transactions/presentation/transactions_bloc.dart';
import 'package:monetra/l10n/app_localizations.dart';

class _MockTransactions extends Mock implements TransactionRepository {}

class _MockAccounts extends Mock implements AccountRepository {}

class _Preferences implements PreferencesRepository {
  @override
  AppPreferences load() => const AppPreferences();
  @override
  Future<void> save(AppPreferences preferences) async {}
}

void main() {
  late _MockTransactions txns;
  setUpAll(
    () => registerFallbackValue(
      Txn(
        accountId: 0,
        type: TxnType.expense,
        amountMinor: 1,
        currency: Currency.lira,
        date: DateTime(2026),
      ),
    ),
  );
  setUp(() {
    txns = _MockTransactions();
    when(() => txns.save(any())).thenAnswer((_) async {});
  });

  Future<void> open(WidgetTester tester, List<Account> accounts) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final accountRepository = _MockAccounts();
    when(accountRepository.watchAll).thenAnswer((_) => Stream.value(accounts));
    final cubit = AccountsCubit(accountRepository);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(_Preferences())),
          BlocProvider(create: (_) => cubit, lazy: false),
          BlocProvider(create: (_) => TransactionsBloc(txns)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const TransactionForm(),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Account account(int id, String name, Currency currency) =>
      Account(id: id, name: name, type: AccountType.bank, currency: currency);
  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('an expense is saved only when complete', (tester) async {
    await open(tester, [account(7, 'Bank', Currency.lira)]);

    await save(tester); // no amount
    expect(find.textContaining('Enter a valid amount'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '1.234,56');
    await save(tester); // no category
    expect(find.byType(TransactionForm), findsOneWidget);
    verifyNever(() => txns.save(any()));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Groceries'));
    await save(tester);
    expect(find.byType(TransactionForm), findsNothing);
    final saved = verify(() => txns.save(captureAny())).captured.single as Txn;
    expect(saved.amountMinor, 123456);
    expect(saved.type, TxnType.expense);
    expect(saved.category, TxnCategory.groceries);
    expect((saved.accountId, saved.currency), (7, Currency.lira));
  });

  testWidgets('a transfer needs a second account in the same currency', (
    tester,
  ) async {
    await open(tester, [
      account(1, 'Bank', Currency.lira),
      account(2, 'Dollars', Currency.usd),
    ]);
    await tester.tap(find.text('Transfer'));
    await tester.enterText(find.byType(TextFormField).first, '10');
    await tester.pumpAndSettle();
    expect(find.text('No other active account uses TRY.'), findsOneWidget);

    await save(tester);
    expect(find.byType(TransactionForm), findsOneWidget);
    verifyZeroInteractions(txns);
  });
}
