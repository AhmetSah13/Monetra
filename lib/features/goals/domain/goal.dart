import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money.dart';

part 'goal.freezed.dart';

/// A goal earmarks money the user already owns. Contributions never touch
/// account balances and are not expenses (see docs/PROJECT_STATUS.md).
@freezed
abstract class Goal with _$Goal {
  const Goal._();
  const factory Goal({
    @Default(0) int id,
    required String name,
    required Currency currency,
    required int targetMinor,
    DateTime? targetDate,
    @Default(0) int savedMinor,
  }) = _Goal;

  double get ratio => (savedMinor / targetMinor).clamp(0, 1).toDouble();
  bool get isComplete => savedMinor >= targetMinor;
}
