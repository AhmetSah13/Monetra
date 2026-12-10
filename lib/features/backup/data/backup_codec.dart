import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database.dart';
import '../../../core/money.dart';
import '../../transactions/domain/txn.dart';

/// The backup is damaged, inconsistent or from another version.
class BackupInvalid implements Exception {
  const BackupInvalid(this.reason);

  /// For logs only.
  final String reason;

  @override
  String toString() => 'BackupInvalid: $reason';
}

class BackupData {
  const BackupData._(this._rows, this.accounts, this.transactions);
  final List<(TableInfo, List<Insertable<Object?>>)> _rows;
  final int accounts;
  final int transactions;
}

/// Turns all financial data into one JSON document and back.
class BackupCodec {
  BackupCodec(this._db);
  final AppDatabase _db;
  static const formatVersion = 1;

  Future<String> export() => _db.transaction(
    () async => jsonEncode({
      'format': formatVersion,
      'schema': _db.schemaVersion,
      'tables': {
        for (final t in _db.financialTables)
          t.actualTableName: [
            for (final row
                in await _db
                    .customSelect('SELECT * FROM ${t.actualTableName}')
                    .get())
              row.data,
          ],
      },
    }),
  );

  /// Checks versions, structure and value types without touching local data.
  Future<BackupData> parse(String json) async {
    try {
      final doc = jsonDecode(json) as Map<String, dynamic>;
      if (doc['format'] != formatVersion ||
          doc['schema'] != _db.schemaVersion) {
        throw BackupInvalid('version ${doc['format']}/${doc['schema']}');
      }
      final tables = doc['tables'] as Map<String, dynamic>;
      final result = <(TableInfo, List<Insertable<Object?>>)>[];
      final counts = <String, int>{};
      for (final t in _db.financialTables) {
        final columns = t.columnsByName.keys.toSet();
        final rows = <Insertable<Object?>>[];
        for (final raw in tables[t.actualTableName] as List<dynamic>) {
          final row = raw as Map<String, dynamic>;
          if (row.length != columns.length || !columns.containsAll(row.keys)) {
            throw BackupInvalid('columns of ${t.actualTableName}');
          }
          // Drift would silently coerce, for example, text into numbers.
          for (final MapEntry(key: name, :value) in row.entries) {
            final ok = t.columnsByName[name]!.type == DriftSqlType.string
                ? value is String?
                : value is int?;
            if (!ok) throw BackupInvalid('$name of ${t.actualTableName}');
          }
          rows.add(await t.map(row) as Insertable<Object?>);
        }
        result.add((t, rows));
        counts[t.actualTableName] = rows.length;
      }
      return BackupData._(
        result,
        counts[_db.accounts.actualTableName]!,
        counts[_db.transactions.actualTableName]!,
      );
    } on BackupInvalid {
      rethrow;
    } on Object catch (e) {
      // Untrusted input: any cast, enum or JSON failure means it is unusable.
      throw BackupInvalid('$e');
    }
  }

  /// Replaces all financial data. Any failure rolls everything back.
  Future<void> restore(BackupData data) async {
    try {
      await _db.transaction(() async {
        await _db.eraseAll();
        for (final (table, rows) in data._rows) {
          for (final row in rows) {
            await _db.into(table).insert(row);
          }
        }
        await _checkIntegrity();
      });
    } on Object catch (e) {
      throw BackupInvalid('$e');
    }
  }

  /// Business rules that table constraints cannot express.
  Future<void> _checkIntegrity() async {
    final income = TxnCategory.forIncome(true)
        .map((c) => "'${c.name}'")
        .join(',');
    final rules = <String, String>{
      'transaction currency':
          'SELECT 1 FROM transactions t JOIN accounts a ON a.id = t.account_id '
          'WHERE t.currency <> a.currency',
      'transaction category':
          'SELECT 1 FROM transactions WHERE '
          "(type IN ('income', 'expense')) <> (category IS NOT NULL) OR "
          "(type = 'income') <> COALESCE(category IN ($income), 0)",
      'transfer legs':
          'SELECT 1 FROM transactions WHERE transfer_id IS NOT NULL '
          "OR type IN ('transferOut', 'transferIn') GROUP BY transfer_id "
          'HAVING transfer_id IS NULL OR COUNT(*) <> 2 '
          "OR SUM(type = 'transferOut') <> 1 OR SUM(type = 'transferIn') <> 1 "
          'OR MIN(amount_minor) <> MAX(amount_minor) '
          'OR MIN(currency) <> MAX(currency) '
          'OR MIN(account_id) = MAX(account_id)',
      'goal savings':
          'SELECT 1 FROM contributions GROUP BY goal_id '
          'HAVING SUM(amount_minor) < 0',
      'budget category': 'SELECT 1 FROM budgets WHERE category IN ($income)',
      'recurring index': 'SELECT 1 FROM recurring_rules WHERE next_index < 0',
      for (final (table, column) in const [
        ('accounts', 'opening_minor'),
        ('transactions', 'amount_minor'),
        ('budgets', 'limit_minor'),
        ('goals', 'target_minor'),
        ('recurring_rules', 'amount_minor'),
      ])
        '$table size':
            'SELECT 1 FROM $table WHERE abs($column) > $maxAmountMinor',
    };
    for (final MapEntry(key: name, value: sql) in rules.entries) {
      if ((await _db.customSelect('$sql LIMIT 1').get()).isNotEmpty) {
        throw BackupInvalid(name);
      }
    }
  }
}
