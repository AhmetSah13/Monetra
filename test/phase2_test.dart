import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:monetra/core/database.dart';
import 'package:monetra/core/demo_data.dart';
import 'package:monetra/core/money.dart';
import 'package:monetra/features/accounts/data/drift_account_repository.dart';
import 'package:monetra/features/accounts/domain/account.dart';
import 'package:monetra/features/backup/data/backup_codec.dart';
import 'package:monetra/features/budgets/data/drift_budget_repository.dart';
import 'package:monetra/features/budgets/domain/budget.dart';
import 'package:monetra/features/goals/data/drift_goal_repository.dart';
import 'package:monetra/features/goals/domain/goal.dart';
import 'package:monetra/features/rates/data/frankfurter_api.dart';
import 'package:monetra/features/rates/domain/rates.dart';
import 'package:monetra/features/recurring/data/drift_recurring_repository.dart';
import 'package:monetra/features/recurring/domain/recurring.dart';
import 'package:monetra/features/reports/domain/csv_report.dart';
import 'package:monetra/features/reports/domain/monthly_pdf.dart';
import 'package:monetra/features/transactions/data/drift_transaction_repository.dart';
import 'package:monetra/features/transactions/domain/txn.dart';
import 'package:monetra/l10n/app_localizations.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  // The migration test reopens a closed database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftTransactionRepository txns;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    accounts = DriftAccountRepository(db);
    txns = DriftTransactionRepository(db);
  });
  tearDown(() => db.close());

  Future<int> account(String name, Currency c) =>
      accounts.save(Account(name: name, type: AccountType.bank, currency: c));

  group('exchange rates', () {
    final rates = RateTable([
      ('2026-12-04', Currency.lira, '50.0'),
      ('2026-12-04', Currency.usd, '1.25'),
      ('2026-12-07', Currency.lira, '55.0005'),
      ('2026-12-07', Currency.usd, '1.1'),
    ]);

    test('converts exactly and rounds half away from zero', () {
      final eur = rates.latest(Currency.eur, Currency.lira)!;
      expect(eur.convert(100), 5500); // 5500.05
      expect(eur.convert(1000), 55001); // 55000.5
      expect(eur.convert(-1000), -55001);
      expect(eur.tenThousandths, 550005);
      // Cross rate: 55.0005 / 1.1 = 50.000454…
      expect(
        rates.latest(Currency.usd, Currency.lira)!.convert(1000000),
        50000455,
      );
      // Larger than a double can represent exactly.
      expect(
        RateTable([('2026-12-04', Currency.lira, '1.000000000001')])
            .latest(Currency.eur, Currency.lira)!
            .convert(1000000000001),
        1000000000002,
      );
    });
    test('uses the last rate on or before the date, and never assumes 1', () {
      int? on(int day) => rates
          .on(DateTime(2026, 12, day), Currency.usd, Currency.lira)
          ?.convert(100);
      expect(on(3), isNull);
      expect(on(4), 4000);
      expect(on(6), 4000); // Sunday
      expect(on(7), 5000);
      expect(on(20), isNull); // more than a week old
      expect(rates.latest(Currency.gbp, Currency.lira), isNull);
      expect(
        RateTable([
          ('2026-12-04', Currency.lira, '0'),
          ('2026-12-04', Currency.usd, '-1'),
          ('2026-12-04', Currency.gbp, 'x'),
        ]).isEmpty,
        isTrue,
      );
    });
    test('estimates report staleness and missing currencies', () {
      final e = BalanceEstimate.of(
        const {Currency.lira: 1000, Currency.usd: 100, Currency.gbp: 7},
        Currency.lira,
        rates,
        DateTime(2026, 12, 12),
      );
      expect(e.minor, 6000);
      expect(e.day, DateTime(2026, 12, 7));
      expect(e.stale, isTrue);
      expect(e.missing, [Currency.gbp]);
    });
    test('historical flow uses each date and counts exclusions', () {
      Txn t(int day, Currency c) => Txn(
        accountId: 1,
        type: TxnType.income,
        amountMinor: 100,
        currency: c,
        date: DateTime(2026, 12, day),
      );
      final flow = ConvertedFlow.of(
        [
          t(4, Currency.usd),
          t(7, Currency.usd),
          t(7, Currency.lira),
          t(7, Currency.gbp),
        ],
        Currency.lira,
        rates,
        from: DateTime(2026, 12),
        until: DateTime(2027),
      );
      expect(flow.incomeMinor, 4000 + 5000 + 100);
      expect(flow.excluded, 1);
    });
    test('parses Frankfurter responses', () {
      final r = LatestRates.fromJson(
        jsonDecode('{"date":"2026-12-10","rates":{"TRY":55.4666,"USD":1}}')
            as Map<String, dynamic>,
      );
      expect(r.rates['TRY'].toString(), '55.4666');
    });
  });

  group('recurring', () {
    late DriftRecurringRepository recurring;
    late int bank;
    setUp(() async {
      recurring = DriftRecurringRepository(db, txns);
      bank = await account('Bank', Currency.lira);
    });
    RecurringRule rule(DateTime start, [Frequency f = Frequency.monthly]) =>
        RecurringRule(
          name: 'Rent',
          accountId: bank,
          amountMinor: 1000,
          category: TxnCategory.housing,
          frequency: f,
          startDate: start,
        );
    final now = DateTime(2026, 4, 1, 8);

    test('month ends clamp and recover; leap years clamp', () {
      final r = rule(DateTime(2026, 1, 31));
      expect(
        [for (var i = 0; i < 4; i++) r.occurrence(i).day],
        [31, 28, 31, 30],
      );
      final leap = rule(DateTime(2028, 2, 29), Frequency.yearly);
      expect(leap.occurrence(1), DateTime(2029, 2, 28, 12));
      expect(leap.occurrence(4), DateTime(2032, 2, 29, 12));
    });
    test('catches up once, even with overlapping calls', () async {
      await recurring.save(rule(DateTime(2026, 2, 1)));
      final counts = await Future.wait([
        recurring.recordDue(now),
        recurring.recordDue(now),
      ]);
      expect(counts.reduce((a, b) => a + b), 3);
      expect(await recurring.recordDue(now), 0);
      final all = await txns.watchAll().first;
      expect(all.map((t) => t.date.month), [4, 3, 2]);
      expect((await accounts.watchAll().first).single.balanceMinor, -3000);
      // A deleted occurrence is not recorded again.
      await txns.delete(all.first);
      expect(await recurring.recordDue(now), 0);
    });
    test('archived accounts wait; resuming skips missed dates', () async {
      await recurring.save(rule(DateTime(2026, 3, 30), Frequency.weekly));
      await accounts.setArchived(bank, archived: true);
      expect(await recurring.recordDue(now), 0);
      await accounts.setArchived(bank, archived: false);
      expect(await recurring.recordDue(now), 1);
      final id = (await recurring.watchAll().first).single.id;
      await recurring.setActive(id, now, active: false);
      final later = DateTime(2026, 5, 5);
      expect(await recurring.recordDue(later), 0);
      await recurring.setActive(id, later, active: true);
      expect(await recurring.recordDue(later), 0);
      expect(
        (await recurring.watchAll().first).single.nextDate,
        DateTime(2026, 5, 11, 12),
      );
    });
  });

  group('backup', () {
    late BackupCodec codec;
    setUp(() async {
      codec = BackupCodec(db);
      await DemoData(
        db,
        accounts,
        txns,
        DriftBudgetRepository(db),
        DriftGoalRepository(db),
      ).load();
      await DriftRecurringRepository(db, txns).save(
        RecurringRule(
          name: 'Müzik',
          accountId: (await accounts.watchAll().first).first.id,
          amountMinor: 5999,
          category: TxnCategory.entertainment,
          frequency: Frequency.monthly,
          startDate: DateTime(2030),
        ),
      );
    });

    test('round trip restores identical data', () async {
      final before = await codec.export();
      final balances = await accounts.watchAll().first;
      await db.eraseAll();
      await codec.restore(await codec.parse(before));
      expect(await codec.export(), before);
      expect(await accounts.watchAll().first, balances);
    });
    test('rejects damaged backups and keeps local data', () async {
      final good = await codec.export();
      String edit(void Function(Map<String, dynamic>) change) {
        final doc = jsonDecode(good) as Map<String, dynamic>;
        change(doc);
        return jsonEncode(doc);
      }

      Map<String, dynamic> first(Map<String, dynamic> d, String table) =>
          ((d['tables'] as Map)[table] as List).first as Map<String, dynamic>;
      for (final bad in [
        '',
        '[]',
        '{"format":1}',
        edit((d) => d['format'] = 2),
        edit((d) => d['schema'] = 1),
        edit((d) => (d['tables'] as Map).remove('goals')),
        edit((d) => first(d, 'accounts').remove('name')),
        edit((d) => first(d, 'accounts')['extra'] = 1),
        edit((d) => first(d, 'transactions')['amount_minor'] = '5'),
        edit((d) => first(d, 'transactions')['amount_minor'] = -5),
        edit((d) => first(d, 'transactions')['currency'] = 'XXX'),
        edit((d) => first(d, 'transactions')['currency'] = 'GBP'),
        edit((d) => first(d, 'transactions')['account_id'] = 999),
        edit((d) => first(d, 'transactions')['category'] = 'groceries'),
        edit(
          (d) => ((d['tables'] as Map)['transactions'] as List).remove(
            ((d['tables'] as Map)['transactions'] as List).firstWhere(
              (t) => (t as Map)['type'] == 'transferIn',
            ),
          ),
        ),
      ]) {
        await expectLater(
          () async => codec.restore(await codec.parse(bad)),
          throwsA(isA<BackupInvalid>()),
        );
        expect(await codec.export(), good);
      }
    });
  });

  test('upgrades a version 1 database without losing data', () async {
    final file = File('${Directory.systemTemp.createTempSync().path}/v1.db');
    var old = AppDatabase(NativeDatabase(file));
    await DriftAccountRepository(old).save(
      const Account(
        name: 'Kept',
        type: AccountType.cash,
        currency: Currency.eur,
        openingMinor: 42,
      ),
    );
    await old.customStatement('DROP TABLE recurring_rules');
    await old.customStatement('DROP TABLE exchange_rates');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();
    old = AppDatabase(NativeDatabase(file));
    final kept = (await DriftAccountRepository(old).watchAll().first).single;
    expect((kept.name, kept.balanceMinor), ('Kept', 42));
    expect(await old.select(old.recurringRules).get(), isEmpty);
    await old.close();
  });

  test('a goal target date can be removed', () async {
    final goals = DriftGoalRepository(db);
    final goal = Goal(
      name: 'Trip',
      currency: Currency.eur,
      targetMinor: 100,
      targetDate: DateTime(2030),
    );
    final id = await goals.save(goal);
    await goals.save(goal.copyWith(id: id, targetDate: null));
    expect((await goals.watchAll().first).single.targetDate, isNull);
  });

  group('reports', () {
    final l = lookupAppLocalizations(const Locale('tr'));
    Txn txn(String note, Currency c, [int minor = 123456]) => Txn(
      accountId: 1,
      type: TxnType.expense,
      amountMinor: minor,
      currency: c,
      category: TxnCategory.education,
      note: note,
      date: DateTime(2026, 12, 5),
    );

    test('CSV escapes, neutralises formulas and keeps Turkish text', () {
      final csv = buildCsv(
        [
          txn('Çağrı, "şık" ığdır', Currency.lira),
          txn('=1+1', Currency.usd, 5),
        ],
        const {1: 'Gündelik'},
        l,
      );
      final lines = csv.split('\r\n');
      expect(csv.codeUnitAt(0), 0xFEFF);
      expect(
        lines[1],
        '2026-12-05,Gider,1234.56,TRY,Eğitim,Gündelik,'
        '"Çağrı, ""şık"" ığdır",',
      );
      expect(lines[2], "2026-12-05,Gider,0.05,USD,Eğitim,Gündelik,'=1+1,");
    });
    test('PDF is generated', () async {
      pw.Font font(String n) => pw.Font.ttf(
        File('assets/fonts/$n.ttf').readAsBytesSync().buffer.asByteData(),
      );
      final bytes = await buildMonthlyPdf(
        month: DateTime(2026, 12),
        monthLabel: 'Aralık 2026',
        txns: [txn('a', Currency.lira), txn('b', Currency.usd, 999)],
        budgets: const [
          Budget(
            category: TxnCategory.education,
            currency: Currency.lira,
            month: 202612,
            limitMinor: 100000,
          ),
        ],
        l: l,
        numberLocale: 'tr_TR',
        regular: font('roboto-regular'),
        bold: font('roboto-bold'),
      );
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });

  test('both languages define the same messages', () {
    Set<String> keys(String code) => {
      for (final k in (jsonDecode(
        File('lib/l10n/app_$code.arb').readAsStringSync(),
      ) as Map<String, dynamic>).keys)
        if (!k.startsWith('@')) k,
    };
    expect(keys('tr'), keys('en'));
  });
}
