// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Monetra';

  @override
  String get navHome => 'Home';

  @override
  String get navActivity => 'Activity';

  @override
  String get navPlan => 'Plan';

  @override
  String get navInsights => 'Insights';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get settings => 'Settings';

  @override
  String get budgets => 'Budgets';

  @override
  String get savingsGoals => 'Savings goals';

  @override
  String get recurring => 'Recurring';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get continueLabel => 'Continue';

  @override
  String get done => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get seeAll => 'See all';

  @override
  String get amount => 'Amount';

  @override
  String get date => 'Date';

  @override
  String get clearDate => 'Remove date';

  @override
  String get currency => 'Currency';

  @override
  String get category => 'Category';

  @override
  String get account => 'Account';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get expenses => 'Expenses';

  @override
  String get net => 'Net';

  @override
  String get transfer => 'Transfer';

  @override
  String get transfers => 'Transfers';

  @override
  String get all => 'All';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get invalidAmount => 'Enter a valid amount, for example 1250,50';

  @override
  String get enterName => 'Enter a name';

  @override
  String get chooseAccount => 'Choose an account';

  @override
  String get typeCash => 'Cash';

  @override
  String get typeBank => 'Bank';

  @override
  String get typeSavings => 'Savings';

  @override
  String get catSalary => 'Salary';

  @override
  String get catFreelance => 'Freelance';

  @override
  String get catInvestment => 'Investment';

  @override
  String get catOtherIncome => 'Other income';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catDining => 'Dining';

  @override
  String get catTransport => 'Transport';

  @override
  String get catHousing => 'Housing';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get catHealth => 'Health';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catEducation => 'Education';

  @override
  String get catOtherExpense => 'Other';

  @override
  String get errTransferEdit => 'Transfers cannot be edited.';

  @override
  String get errCategoryType => 'Choose a category that matches the type.';

  @override
  String get errCurrencyMismatch => 'Currency must match the account.';

  @override
  String get errTxnMissing => 'This transaction no longer exists.';

  @override
  String get errSameAccount => 'Choose two different accounts.';

  @override
  String get errTransferCurrency => 'Both accounts must use the same currency.';

  @override
  String errInsufficient(String account) {
    return 'Insufficient balance in $account.';
  }

  @override
  String get errAmount => 'Enter a valid amount greater than zero.';

  @override
  String get errAccountMissing => 'Account not found.';

  @override
  String get errArchived => 'Archived accounts are read-only.';

  @override
  String get errOverdraw => 'You cannot withdraw more than saved.';

  @override
  String get errChooseCategory => 'Choose a category.';

  @override
  String archiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveBody =>
      'Its balance leaves your totals and it becomes read-only. History is kept and you can restore it any time.';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

  @override
  String get accountNotFound => 'Account not found';

  @override
  String get mayBeRemoved => 'It may have been removed.';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get archivedReadOnly => 'Archived · read-only';

  @override
  String typeBalance(String type) {
    return '$type balance';
  }

  @override
  String get history => 'History';

  @override
  String get noAccountTxns => 'No transactions in this account yet.';

  @override
  String get addAccount => 'Add account';

  @override
  String get noAccounts => 'No accounts yet';

  @override
  String get noAccountsBody =>
      'Add cash, a bank account or savings to get started.';

  @override
  String totalIn(String code) {
    return 'Total in $code';
  }

  @override
  String get active => 'Active';

  @override
  String get archived => 'Archived';

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get accountName => 'Account name';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String monthsN(String n) {
    return '$n months';
  }

  @override
  String get nothingToChart => 'Nothing to chart yet';

  @override
  String nothingToChartBody(String code) {
    return 'Income and expenses in $code will appear here.';
  }

  @override
  String get incomeAndExpenses => 'Income and expenses';

  @override
  String get monthlyNet => 'Monthly net';

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String get noExpensesPeriod => 'No expenses in this period.';

  @override
  String get spent => 'Spent';

  @override
  String amountOf(String part, String total) {
    return '$part of $total';
  }

  @override
  String get overBudget => 'over budget';

  @override
  String get left => 'left';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get noBudgets => 'No budgets this month';

  @override
  String get noBudgetsBody =>
      'Set a spending limit for a category to track it here.';

  @override
  String get addBudget => 'Add budget';

  @override
  String get copyLastMonth => 'Copy last month';

  @override
  String get newBudget => 'New budget';

  @override
  String get editBudget => 'Edit budget';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get welcomeTitle => 'Your money, in one place';

  @override
  String get welcomeBody =>
      'Add your first account, or explore with synthetic demo data.';

  @override
  String get createAccount => 'Create account';

  @override
  String get loadDemo => 'Load demo data';

  @override
  String get spendingThisMonth => 'Spending this month';

  @override
  String get noSpendingMonth => 'No spending recorded this month.';

  @override
  String get noBudgetsMonth => 'No budgets set for this month.';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get noTxnsYet => 'No transactions yet.';

  @override
  String totalBalance(String code) {
    return 'Total balance · $code';
  }

  @override
  String get noGoals => 'Save for something';

  @override
  String get noGoalsBody => 'Create a goal and earmark money towards it.';

  @override
  String get addGoal => 'Add goal';

  @override
  String get goalsHint =>
      'Goals earmark money you already have. They do not change account balances.';

  @override
  String get goalReached => 'Goal reached';

  @override
  String get noTargetDate => 'No target date';

  @override
  String byDate(String date) {
    return 'By $date';
  }

  @override
  String get addMoney => 'Add money';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get addToGoal => 'Add to goal';

  @override
  String get add => 'Add';

  @override
  String get newGoal => 'New goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get goalName => 'Goal name';

  @override
  String get targetAmount => 'Target amount';

  @override
  String get targetDateOptional => 'Target date (optional)';

  @override
  String get searchHint => 'Search notes and categories';

  @override
  String get noTxnsTitle => 'No transactions yet';

  @override
  String get noTxnsBody => 'Add your first income or expense.';

  @override
  String get noMatch => 'Nothing matches';

  @override
  String get noMatchBody => 'Try another search or filter.';

  @override
  String get noActiveAccount => 'No active account';

  @override
  String get noActiveAccountBody =>
      'Create an account before adding transactions.';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get newTransaction => 'New transaction';

  @override
  String noOtherAccount(String code) {
    return 'No other active account uses $code.';
  }

  @override
  String get deleteTransferTitle => 'Delete transfer?';

  @override
  String get deleteTransferBody =>
      'Both sides of this transfer will be removed.';

  @override
  String get txnDeleted => 'Transaction deleted';

  @override
  String get eraseWarning =>
      'All accounts, transactions, budgets and goals on this device will be permanently removed first.';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get formats => 'Language and formats';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get automatic => 'Automatic';

  @override
  String get mainCurrency => 'Main currency';

  @override
  String get numbers => 'Numbers';

  @override
  String get dates => 'Dates';

  @override
  String get data => 'Data';

  @override
  String get demoSubtitle => 'Synthetic sample finances';

  @override
  String get loadDemoTitle => 'Load demo data?';

  @override
  String get eraseAll => 'Erase all data';

  @override
  String get eraseAllTitle => 'Erase all data?';

  @override
  String get exchangeRates => 'Exchange rates';

  @override
  String estimatedTotal(String code) {
    return 'Estimated total in $code';
  }

  @override
  String estimateNote(String date) {
    return 'Estimate at current rates, $date';
  }

  @override
  String get staleSuffix => 'may be out of date';

  @override
  String excludedNote(String codes) {
    return 'Not included, no rate: $codes';
  }

  @override
  String get rateUnavailable =>
      'No exchange rate available. Connect to the internet and refresh.';

  @override
  String convertedTitle(String code) {
    return 'All currencies in $code';
  }

  @override
  String get convertedNote =>
      'Each transaction converted at the rate of its own date. Original amounts are unchanged.';

  @override
  String txnsExcluded(String n) {
    return '$n transactions without a rate are not included.';
  }

  @override
  String rateDate(String date) {
    return 'Rates of $date';
  }

  @override
  String get ratesStale => 'These rates are more than four days old.';

  @override
  String get ratesOffline => 'Could not refresh. Showing saved rates.';

  @override
  String get ratesSource =>
      'European Central Bank reference rates via Frankfurter. Published on working days; for information only.';

  @override
  String get noRecurring => 'Nothing recurring yet';

  @override
  String get noRecurringBody =>
      'Add a salary, rent or subscription. Monetra records it when it falls due.';

  @override
  String get addRecurring => 'Add recurring';

  @override
  String get newRecurring => 'New recurring transaction';

  @override
  String get editRecurring => 'Edit recurring transaction';

  @override
  String get name => 'Name';

  @override
  String get repeat => 'Repeats';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get nextDate => 'Next date';

  @override
  String get subscription => 'Subscription';

  @override
  String get subscriptions => 'Subscriptions';

  @override
  String perYear(String amount) {
    return '$amount per year';
  }

  @override
  String get remindMe => 'Remind me on the day';

  @override
  String get remindHint => 'Around 09:00. The system may deliver it later.';

  @override
  String get paused => 'Paused';

  @override
  String get pausedArchived => 'Paused: account archived';

  @override
  String get activeRule => 'Active';

  @override
  String nextOn(String date) {
    return 'Next $date';
  }

  @override
  String get recurringHint =>
      'Due transactions are recorded when you open Monetra.';

  @override
  String recordedN(String n) {
    return 'Recurring transactions recorded: $n';
  }

  @override
  String get notificationsDenied =>
      'Notifications are turned off for Monetra. Allow them in system settings.';

  @override
  String reminderTitle(String name) {
    return '$name is due today';
  }

  @override
  String get reminderBody => 'Open Monetra to record it.';

  @override
  String get reminderChannel => 'Recurring reminders';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockHint =>
      'Fingerprint, face or screen lock. Data on the device is not separately encrypted.';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock Monetra';

  @override
  String get locked => 'Monetra is locked';

  @override
  String get authUnavailable =>
      'No fingerprint, face or screen lock is set up. Add one in system settings.';

  @override
  String get authLockedOut => 'Too many attempts. Try again later.';

  @override
  String get authFailed => 'Could not verify your identity.';

  @override
  String get authCancelled => 'Authentication was cancelled.';

  @override
  String get reports => 'Reports and export';

  @override
  String get exportCsv => 'Export transactions (CSV)';

  @override
  String get exportCsvHint => 'Full history in original currencies';

  @override
  String get monthlyPdf => 'Monthly report (PDF)';

  @override
  String get monthlyPdfHint => 'One section per currency';

  @override
  String get exportFailed => 'The report could not be created.';

  @override
  String get reportTitle => 'Monthly financial report';

  @override
  String get reportEmpty => 'No activity in this month.';

  @override
  String get budgetSummary => 'Budget summary';

  @override
  String get limit => 'Limit';

  @override
  String get remaining => 'Remaining';

  @override
  String get type => 'Type';

  @override
  String get note => 'Note';

  @override
  String get transferOut => 'Transfer out';

  @override
  String get transferIn => 'Transfer in';

  @override
  String get transferId => 'Transfer ID';

  @override
  String get reportFooter =>
      'Transfers are excluded. Currencies are never combined.';

  @override
  String get backup => 'Cloud backup';

  @override
  String get backupHint => 'Optional, manual backup with Firebase';

  @override
  String get backupDisabled =>
      'This build has no Firebase configuration. Everything else works without it.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get invalidPassword => 'Use at least 6 characters';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signInFailed =>
      'Could not sign in. Check your details and connection.';

  @override
  String get backUpNow => 'Back up now';

  @override
  String get backUpNowHint => 'Replaces your previous cloud backup';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get restoreHint => 'Replaces all financial data on this device';

  @override
  String get restoreTitle => 'Replace local data?';

  @override
  String restoreBody(String date, String accounts, String txns) {
    return 'The backup from $date holds $accounts accounts and $txns transactions. It will replace everything on this device.';
  }

  @override
  String get replace => 'Replace';

  @override
  String get backupDone => 'Backup completed';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get noBackup => 'No backup found for this account.';

  @override
  String get backupInvalid =>
      'The backup is damaged or from an incompatible version. Nothing was changed.';

  @override
  String get cloudFailed => 'Could not reach the backup service.';
}
