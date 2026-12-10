enum FinanceError {
  transferEdit,
  categoryType,
  currencyMismatch,
  txnMissing,
  sameAccount,
  transferCurrency,
  insufficient,
  amount,
  accountMissing,
  archived,
  overdraw,
  chooseCategory,
}

/// A business-rule violation. The UI translates [error] for the user.
class FinanceException implements Exception {
  const FinanceException(this.error, [this.detail = '']);
  final FinanceError error;

  /// The account name for [FinanceError.insufficient].
  final String detail;

  @override
  String toString() => 'FinanceException(${error.name})';
}
