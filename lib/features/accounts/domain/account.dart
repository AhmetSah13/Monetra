import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/money.dart';

part 'account.freezed.dart';

enum AccountType { cash, bank, savings }

@freezed
abstract class Account with _$Account {
  const factory Account({
    @Default(0) int id,
    required String name,
    required AccountType type,
    required Currency currency,
    @Default(0) int openingMinor,
    @Default(0) int balanceMinor,
    @Default(false) bool archived,
  }) = _Account;
}

/// Sums active balances per currency. Currencies are never mixed.
Map<Currency, int> totalsByCurrency(Iterable<Account> accounts) {
  final totals = <Currency, int>{};
  for (final a in accounts.where((a) => !a.archived)) {
    totals.update(
      a.currency,
      (v) => v + a.balanceMinor,
      ifAbsent: () => a.balanceMinor,
    );
  }
  return totals;
}
