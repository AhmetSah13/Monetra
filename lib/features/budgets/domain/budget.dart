import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money.dart';
import '../../transactions/domain/txn.dart';

part 'budget.freezed.dart';

int monthKey(DateTime d) => d.year * 100 + d.month;

@freezed
abstract class Budget with _$Budget {
  const factory Budget({
    @Default(0) int id,
    required TxnCategory category,
    required Currency currency,
    required int month,
    required int limitMinor,
  }) = _Budget;
}

class BudgetProgress {
  const BudgetProgress(this.budget, this.spentMinor);

  /// Only expenses in the same category, currency and month count.
  factory BudgetProgress.of(Budget b, Iterable<Txn> txns) => BudgetProgress(
    b,
    txns
        .where(
          (t) =>
              t.type == TxnType.expense &&
              t.category == b.category &&
              t.currency == b.currency &&
              monthKey(t.date) == b.month,
        )
        .fold(0, (sum, t) => sum + t.amountMinor),
  );

  final Budget budget;
  final int spentMinor;

  int get remainingMinor => budget.limitMinor - spentMinor;
  bool get isOver => remainingMinor < 0;

  /// For display only; may exceed 1.
  double get ratio => spentMinor / budget.limitMinor;
}
