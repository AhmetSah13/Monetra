import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money.dart';

part 'txn.freezed.dart';

enum TxnType {
  income,
  expense,
  transferOut,
  transferIn;

  bool get isTransfer => this == transferOut || this == transferIn;
  bool get isInflow => this == income || this == transferIn;
}

enum TxnCategory {
  salary(isIncome: true),
  freelance(isIncome: true),
  investment(isIncome: true),
  otherIncome(isIncome: true),
  groceries(),
  dining(),
  transport(),
  housing(),
  utilities(),
  health(),
  shopping(),
  entertainment(),
  education(),
  otherExpense();

  const TxnCategory({this.isIncome = false});
  final bool isIncome;

  static List<TxnCategory> forIncome(bool income) =>
      values.where((c) => c.isIncome == income).toList();
}

@freezed
abstract class Txn with _$Txn {
  const factory Txn({
    @Default(0) int id,
    required int accountId,
    required TxnType type,
    required int amountMinor,
    required Currency currency,
    TxnCategory? category,
    @Default('') String note,
    required DateTime date,
    int? transferId,
  }) = _Txn;
}
