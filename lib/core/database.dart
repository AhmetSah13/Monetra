// Drift's documented CHECK-constraint syntax refers to the column itself.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../features/accounts/domain/account.dart';
import '../features/recurring/domain/recurring.dart';
import '../features/transactions/domain/txn.dart';
import 'money.dart';

part 'database.g.dart';

class CurrencyConverter extends TypeConverter<Currency, String> {
  const CurrencyConverter();
  @override
  Currency fromSql(String fromDb) => Currency.fromCode(fromDb);
  @override
  String toSql(Currency value) => value.code;
}

@DataClassName('AccountRow')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get type => textEnum<AccountType>()();
  TextColumn get currency => text().map(const CurrencyConverter())();
  IntColumn get openingMinor => integer()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('TransactionRow')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  TextColumn get type => textEnum<TxnType>()();
  IntColumn get amountMinor =>
      integer().check(amountMinor.isBiggerThanValue(0))();
  TextColumn get currency => text().map(const CurrencyConverter())();
  TextColumn get category => textEnum<TxnCategory>().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();

  /// Shared by both legs of one transfer; null for income and expenses.
  IntColumn get transferId => integer().nullable()();
}

@DataClassName('BudgetRow')
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => textEnum<TxnCategory>()();
  TextColumn get currency => text().map(const CurrencyConverter())();

  /// Calendar month encoded as yyyyMM.
  IntColumn get month => integer()();
  IntColumn get limitMinor =>
      integer().check(limitMinor.isBiggerThanValue(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {category, currency, month},
  ];
}

@DataClassName('GoalRow')
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get currency => text().map(const CurrencyConverter())();
  IntColumn get targetMinor =>
      integer().check(targetMinor.isBiggerThanValue(0))();
  DateTimeColumn get targetDate => dateTime().nullable()();
}

/// Signed ledger: positive amounts are contributions, negative withdrawals.
@DataClassName('ContributionRow')
class Contributions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(Goals, #id)();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get date => dateTime()();
}

/// One row per recurring income or expense. `nextIndex` is the first occurrence
/// not yet recorded; it advances in the same database transaction that inserts
/// the ledger row, so an occurrence cannot be recorded twice.
@DataClassName('RecurringRow')
class RecurringRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get amountMinor =>
      integer().check(amountMinor.isBiggerThanValue(0))();
  TextColumn get category => textEnum<TxnCategory>()();
  TextColumn get frequency => textEnum<Frequency>()();
  DateTimeColumn get startDate => dateTime()();
  IntColumn get nextIndex => integer().withDefault(const Constant(0))();
  BoolColumn get subscription => boolean().withDefault(const Constant(false))();
  BoolColumn get remind => boolean().withDefault(const Constant(false))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Cached reference rates: units of the currency per one euro, as exact text.
@DataClassName('RateRow')
class ExchangeRates extends Table {
  /// yyyy-MM-dd, as published.
  TextColumn get day => text()();
  TextColumn get currency => text().map(const CurrencyConverter())();
  TextColumn get rate => text()();

  @override
  Set<Column> get primaryKey => {day, currency};
}

@DriftDatabase(
  tables: [
    Accounts,
    Transactions,
    Budgets,
    Goals,
    Contributions,
    RecurringRules,
    ExchangeRates,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, _) async {
      if (from < 2) {
        await m.createTable(recurringRules);
        await m.createTable(exchangeRates);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Balances are always derived from the ledger, never stored.
  Selectable<(AccountRow, int)> accountsWithBalance({int? id}) => customSelect(
    '''
    SELECT a.*, a.opening_minor + COALESCE((
      SELECT SUM(CASE WHEN t.type IN ('income', 'transferIn')
                 THEN t.amount_minor ELSE -t.amount_minor END)
      FROM transactions t WHERE t.account_id = a.id), 0) AS balance
    FROM accounts a ${id == null ? '' : 'WHERE a.id = ?'}
    ORDER BY a.archived, a.id
    ''',
    variables: [if (id != null) Variable.withInt(id)],
    readsFrom: {accounts, transactions},
  ).map((row) => (accounts.map(row.data), row.read<int>('balance')));

  /// User data in parent-to-child order. Cached public rates are not included.
  List<TableInfo> get financialTables => [
    for (final t in allTables)
      if (t != exchangeRates) t,
  ];

  Future<void> eraseAll() => transaction(() async {
    // Children are declared after their parents, so delete in reverse.
    for (final table in financialTables.reversed) {
      await delete(table).go();
    }
  });
}
