// Runs the real app on a device. All of its Monetra data is erased first, so
// never run this on a device that holds data you want to keep.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:monetra/app/app.dart';
import 'package:monetra/app/di.dart';
import 'package:monetra/core/database.dart';
import 'package:monetra/core/ui.dart';
import 'package:monetra/features/accounts/domain/account.dart';
import 'package:monetra/features/accounts/domain/account_repository.dart';
import 'package:monetra/core/money.dart';
import 'package:monetra/features/settings/domain/app_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(const MonetraApp(lockEnabled: false));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    await configureDependencies();
    await getIt<AppDatabase>().eraseAll();
    await getIt<PreferencesRepository>().save(
      const AppPreferences(
        language: AppLanguage.english,
        numberStyle: NumberStyle.english,
      ),
    );
    for (final (name, opening) in [('Bank', 100000), ('Cash', 20000)]) {
      await getIt<AccountRepository>().save(
        Account(
          name: name,
          type: AccountType.bank,
          currency: Currency.lira,
          openingMinor: opening,
        ),
      );
    }
  });

  /// Disposes the app and closes its database file.
  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await getIt<AppDatabase>().close();
    await getIt.reset();
  }

  /// The three figures of the home card: total, income and expenses.
  List<String> homeFigures(WidgetTester tester) => [
    for (final w in tester.widgetList<Text>(
      find.descendant(
        of: find.byType(AnimatedMoney),
        matching: find.byType(Text),
      ),
    ))
      w.data!,
  ].take(3).toList();

  Future<void> addTransaction(
    WidgetTester tester,
    String amount,
    Future<void> Function() fill,
  ) async {
    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pumpAndSettle();
    await fill();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, amount);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(save, findsNothing);
  }

  Future<void> expectBalances(
    WidgetTester tester,
    String bank,
    String cash,
  ) async {
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    for (final (name, balance) in [('Bank', bank), ('Cash', cash)]) {
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(name),
            matching: find.byType(AppCard),
          ),
          matching: find.text(balance),
        ),
        findsOneWidget,
        reason: name,
      );
    }
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
  }

  testWidgets('an expense changes the balance and survives a restart', (
    tester,
  ) async {
    await launch(tester);
    expect(homeFigures(tester), ['₺1,200.00', '₺0.00', '₺0.00']);

    await addTransaction(tester, '250.75', () async {
      final chip = find.widgetWithText(ChoiceChip, 'Groceries');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
    });
    expect(homeFigures(tester), ['₺949.25', '₺0.00', '₺250.75']);
    await expectBalances(tester, '₺749.25', '₺200.00');

    await shutDown(tester);
    await configureDependencies();
    await launch(tester);
    expect(homeFigures(tester), ['₺949.25', '₺0.00', '₺250.75']);
    await expectBalances(tester, '₺749.25', '₺200.00');
    await shutDown(tester);
  });

  testWidgets('a transfer moves money without income or expense', (
    tester,
  ) async {
    await launch(tester);
    final before = homeFigures(tester);
    expect(before, ['₺1,200.00', '₺0.00', '₺0.00']);

    await addTransaction(tester, '300', () async {
      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Cash · ').last);
    });
    expect(homeFigures(tester), before);
    await expectBalances(tester, '₺700.00', '₺500.00');
    await shutDown(tester);
  });
}
