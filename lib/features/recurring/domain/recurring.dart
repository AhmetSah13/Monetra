import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transactions/domain/txn.dart';

part 'recurring.freezed.dart';

enum Frequency {
  weekly(52),
  monthly(12),
  yearly(1);

  const Frequency(this.perYear);
  final int perYear;
}

@freezed
abstract class RecurringRule with _$RecurringRule {
  const RecurringRule._();
  const factory RecurringRule({
    @Default(0) int id,
    required String name,
    required int accountId,
    required int amountMinor,
    required TxnCategory category,
    required Frequency frequency,

    /// Occurrence 0. Later ones are computed from it, so a rule that starts on
    /// the 31st returns to the 31st after shorter months.
    required DateTime startDate,

    /// The first occurrence not yet recorded.
    @Default(0) int nextIndex,
    @Default(false) bool subscription,
    @Default(false) bool remind,
    @Default(true) bool active,
  }) = _RecurringRule;

  DateTime get nextDate => occurrence(nextIndex);

  /// Noon avoids daylight-saving shifts moving a date to its neighbour.
  DateTime occurrence(int n) {
    final s = startDate;
    switch (frequency) {
      case Frequency.weekly:
        return DateTime(s.year, s.month, s.day + 7 * n, 12);
      case Frequency.monthly || Frequency.yearly:
        final month = s.month + (frequency == Frequency.monthly ? n : 12 * n);
        final lastDay = DateTime(s.year, month + 1, 0).day;
        return DateTime(s.year, month, s.day.clamp(1, lastDay), 12);
    }
  }

  bool isDue(DateTime now) =>
      !nextDate.isAfter(DateTime(now.year, now.month, now.day, 12));
}

abstract interface class RecurringRepository {
  Stream<List<RecurringRule>> watchAll();
  Future<void> save(RecurringRule rule);

  /// Already recorded transactions are kept.
  Future<void> delete(int id);

  /// Resuming skips occurrences that fell due while paused.
  Future<void> setActive(int id, DateTime now, {required bool active});

  /// Records every due occurrence exactly once; returns how many were added.
  /// Rules on archived accounts wait until the account is restored.
  Future<int> recordDue(DateTime now);
}
