import '../features/accounts/domain/account.dart';
import '../features/recurring/domain/recurring.dart';
import '../features/transactions/domain/txn.dart';
import '../l10n/app_localizations.dart';
import 'finance_exception.dart';

/// Localized names for domain values.
extension CategoryLabel on TxnCategory {
  String label(AppLocalizations l) => switch (this) {
    TxnCategory.salary => l.catSalary,
    TxnCategory.freelance => l.catFreelance,
    TxnCategory.investment => l.catInvestment,
    TxnCategory.otherIncome => l.catOtherIncome,
    TxnCategory.groceries => l.catGroceries,
    TxnCategory.dining => l.catDining,
    TxnCategory.transport => l.catTransport,
    TxnCategory.housing => l.catHousing,
    TxnCategory.utilities => l.catUtilities,
    TxnCategory.health => l.catHealth,
    TxnCategory.shopping => l.catShopping,
    TxnCategory.entertainment => l.catEntertainment,
    TxnCategory.education => l.catEducation,
    TxnCategory.otherExpense => l.catOtherExpense,
  };
}

extension AccountTypeLabel on AccountType {
  String label(AppLocalizations l) => switch (this) {
    AccountType.cash => l.typeCash,
    AccountType.bank => l.typeBank,
    AccountType.savings => l.typeSavings,
  };
}

extension FrequencyLabel on Frequency {
  String label(AppLocalizations l) => switch (this) {
    Frequency.weekly => l.weekly,
    Frequency.monthly => l.monthly,
    Frequency.yearly => l.yearly,
  };
}

extension FinanceErrorLabel on FinanceException {
  String text(AppLocalizations l) => switch (error) {
    FinanceError.transferEdit => l.errTransferEdit,
    FinanceError.categoryType => l.errCategoryType,
    FinanceError.currencyMismatch => l.errCurrencyMismatch,
    FinanceError.txnMissing => l.errTxnMissing,
    FinanceError.sameAccount => l.errSameAccount,
    FinanceError.transferCurrency => l.errTransferCurrency,
    FinanceError.insufficient => l.errInsufficient(detail),
    FinanceError.amount => l.errAmount,
    FinanceError.accountMissing => l.errAccountMissing,
    FinanceError.archived => l.errArchived,
    FinanceError.overdraw => l.errOverdraw,
    FinanceError.chooseCategory => l.errChooseCategory,
  };
}
