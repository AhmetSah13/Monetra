import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Monetra'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @savingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get savingsGoals;

  /// No description provided for @recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurring;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Remove date'**
  String get clearDate;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfers;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount, for example 1250,50'**
  String get invalidAmount;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get chooseAccount;

  /// No description provided for @typeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get typeCash;

  /// No description provided for @typeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get typeBank;

  /// No description provided for @typeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get typeSavings;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get catFreelance;

  /// No description provided for @catInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get catInvestment;

  /// No description provided for @catOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other income'**
  String get catOtherIncome;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catDining.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get catDining;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get catHousing;

  /// No description provided for @catUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get catUtilities;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catEntertainment;

  /// No description provided for @catEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get catEducation;

  /// No description provided for @catOtherExpense.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOtherExpense;

  /// No description provided for @errTransferEdit.
  ///
  /// In en, this message translates to:
  /// **'Transfers cannot be edited.'**
  String get errTransferEdit;

  /// No description provided for @errCategoryType.
  ///
  /// In en, this message translates to:
  /// **'Choose a category that matches the type.'**
  String get errCategoryType;

  /// No description provided for @errCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Currency must match the account.'**
  String get errCurrencyMismatch;

  /// No description provided for @errTxnMissing.
  ///
  /// In en, this message translates to:
  /// **'This transaction no longer exists.'**
  String get errTxnMissing;

  /// No description provided for @errSameAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose two different accounts.'**
  String get errSameAccount;

  /// No description provided for @errTransferCurrency.
  ///
  /// In en, this message translates to:
  /// **'Both accounts must use the same currency.'**
  String get errTransferCurrency;

  /// No description provided for @errInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient balance in {account}.'**
  String errInsufficient(String account);

  /// No description provided for @errAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount greater than zero.'**
  String get errAmount;

  /// No description provided for @errAccountMissing.
  ///
  /// In en, this message translates to:
  /// **'Account not found.'**
  String get errAccountMissing;

  /// No description provided for @errArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived accounts are read-only.'**
  String get errArchived;

  /// No description provided for @errOverdraw.
  ///
  /// In en, this message translates to:
  /// **'You cannot withdraw more than saved.'**
  String get errOverdraw;

  /// No description provided for @errChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get errChooseCategory;

  /// No description provided for @archiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String archiveTitle(String name);

  /// No description provided for @archiveBody.
  ///
  /// In en, this message translates to:
  /// **'Its balance leaves your totals and it becomes read-only. History is kept and you can restore it any time.'**
  String get archiveBody;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get accountNotFound;

  /// No description provided for @mayBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed.'**
  String get mayBeRemoved;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @archivedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Archived · read-only'**
  String get archivedReadOnly;

  /// No description provided for @typeBalance.
  ///
  /// In en, this message translates to:
  /// **'{type} balance'**
  String typeBalance(String type);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noAccountTxns.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this account yet.'**
  String get noAccountTxns;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get noAccounts;

  /// No description provided for @noAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'Add cash, a bank account or savings to get started.'**
  String get noAccountsBody;

  /// No description provided for @totalIn.
  ///
  /// In en, this message translates to:
  /// **'Total in {code}'**
  String totalIn(String code);

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @monthsN.
  ///
  /// In en, this message translates to:
  /// **'{n} months'**
  String monthsN(String n);

  /// No description provided for @nothingToChart.
  ///
  /// In en, this message translates to:
  /// **'Nothing to chart yet'**
  String get nothingToChart;

  /// No description provided for @nothingToChartBody.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses in {code} will appear here.'**
  String nothingToChartBody(String code);

  /// No description provided for @incomeAndExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get incomeAndExpenses;

  /// No description provided for @monthlyNet.
  ///
  /// In en, this message translates to:
  /// **'Monthly net'**
  String get monthlyNet;

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get spendingByCategory;

  /// No description provided for @noExpensesPeriod.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get noExpensesPeriod;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @amountOf.
  ///
  /// In en, this message translates to:
  /// **'{part} of {total}'**
  String amountOf(String part, String total);

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'over budget'**
  String get overBudget;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get left;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @noBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets this month'**
  String get noBudgets;

  /// No description provided for @noBudgetsBody.
  ///
  /// In en, this message translates to:
  /// **'Set a spending limit for a category to track it here.'**
  String get noBudgetsBody;

  /// No description provided for @addBudget.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get addBudget;

  /// No description provided for @copyLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Copy last month'**
  String get copyLastMonth;

  /// No description provided for @newBudget.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get newBudget;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get editBudget;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money, in one place'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first account, or explore with synthetic demo data.'**
  String get welcomeBody;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @loadDemo.
  ///
  /// In en, this message translates to:
  /// **'Load demo data'**
  String get loadDemo;

  /// No description provided for @spendingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spending this month'**
  String get spendingThisMonth;

  /// No description provided for @noSpendingMonth.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded this month.'**
  String get noSpendingMonth;

  /// No description provided for @noBudgetsMonth.
  ///
  /// In en, this message translates to:
  /// **'No budgets set for this month.'**
  String get noBudgetsMonth;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @noTxnsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get noTxnsYet;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance · {code}'**
  String totalBalance(String code);

  /// No description provided for @noGoals.
  ///
  /// In en, this message translates to:
  /// **'Save for something'**
  String get noGoals;

  /// No description provided for @noGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'Create a goal and earmark money towards it.'**
  String get noGoalsBody;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get addGoal;

  /// No description provided for @goalsHint.
  ///
  /// In en, this message translates to:
  /// **'Goals earmark money you already have. They do not change account balances.'**
  String get goalsHint;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @noTargetDate.
  ///
  /// In en, this message translates to:
  /// **'No target date'**
  String get noTargetDate;

  /// No description provided for @byDate.
  ///
  /// In en, this message translates to:
  /// **'By {date}'**
  String byDate(String date);

  /// No description provided for @addMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get addMoney;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @addToGoal.
  ///
  /// In en, this message translates to:
  /// **'Add to goal'**
  String get addToGoal;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalName;

  /// No description provided for @targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get targetAmount;

  /// No description provided for @targetDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get targetDateOptional;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes and categories'**
  String get searchHint;

  /// No description provided for @noTxnsTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTxnsTitle;

  /// No description provided for @noTxnsBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first income or expense.'**
  String get noTxnsBody;

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatch;

  /// No description provided for @noMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another search or filter.'**
  String get noMatchBody;

  /// No description provided for @noActiveAccount.
  ///
  /// In en, this message translates to:
  /// **'No active account'**
  String get noActiveAccount;

  /// No description provided for @noActiveAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Create an account before adding transactions.'**
  String get noActiveAccountBody;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editTransaction;

  /// No description provided for @newTransaction.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get newTransaction;

  /// No description provided for @noOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'No other active account uses {code}.'**
  String noOtherAccount(String code);

  /// No description provided for @deleteTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transfer?'**
  String get deleteTransferTitle;

  /// No description provided for @deleteTransferBody.
  ///
  /// In en, this message translates to:
  /// **'Both sides of this transfer will be removed.'**
  String get deleteTransferBody;

  /// No description provided for @txnDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get txnDeleted;

  /// No description provided for @eraseWarning.
  ///
  /// In en, this message translates to:
  /// **'All accounts, transactions, budgets and goals on this device will be permanently removed first.'**
  String get eraseWarning;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @formats.
  ///
  /// In en, this message translates to:
  /// **'Language and formats'**
  String get formats;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @mainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get mainCurrency;

  /// No description provided for @numbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numbers;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @demoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Synthetic sample finances'**
  String get demoSubtitle;

  /// No description provided for @loadDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Load demo data?'**
  String get loadDemoTitle;

  /// No description provided for @eraseAll.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get eraseAll;

  /// No description provided for @eraseAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase all data?'**
  String get eraseAllTitle;

  /// No description provided for @exchangeRates.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get exchangeRates;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total in {code}'**
  String estimatedTotal(String code);

  /// No description provided for @estimateNote.
  ///
  /// In en, this message translates to:
  /// **'Estimate at current rates, {date}'**
  String estimateNote(String date);

  /// No description provided for @staleSuffix.
  ///
  /// In en, this message translates to:
  /// **'may be out of date'**
  String get staleSuffix;

  /// No description provided for @excludedNote.
  ///
  /// In en, this message translates to:
  /// **'Not included, no rate: {codes}'**
  String excludedNote(String codes);

  /// No description provided for @rateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No exchange rate available. Connect to the internet and refresh.'**
  String get rateUnavailable;

  /// No description provided for @convertedTitle.
  ///
  /// In en, this message translates to:
  /// **'All currencies in {code}'**
  String convertedTitle(String code);

  /// No description provided for @convertedNote.
  ///
  /// In en, this message translates to:
  /// **'Each transaction converted at the rate of its own date. Original amounts are unchanged.'**
  String get convertedNote;

  /// No description provided for @txnsExcluded.
  ///
  /// In en, this message translates to:
  /// **'{n} transactions without a rate are not included.'**
  String txnsExcluded(String n);

  /// No description provided for @rateDate.
  ///
  /// In en, this message translates to:
  /// **'Rates of {date}'**
  String rateDate(String date);

  /// No description provided for @ratesStale.
  ///
  /// In en, this message translates to:
  /// **'These rates are more than four days old.'**
  String get ratesStale;

  /// No description provided for @ratesOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Showing saved rates.'**
  String get ratesOffline;

  /// No description provided for @ratesSource.
  ///
  /// In en, this message translates to:
  /// **'European Central Bank reference rates via Frankfurter. Published on working days; for information only.'**
  String get ratesSource;

  /// No description provided for @noRecurring.
  ///
  /// In en, this message translates to:
  /// **'Nothing recurring yet'**
  String get noRecurring;

  /// No description provided for @noRecurringBody.
  ///
  /// In en, this message translates to:
  /// **'Add a salary, rent or subscription. Monetra records it when it falls due.'**
  String get noRecurringBody;

  /// No description provided for @addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add recurring'**
  String get addRecurring;

  /// No description provided for @newRecurring.
  ///
  /// In en, this message translates to:
  /// **'New recurring transaction'**
  String get newRecurring;

  /// No description provided for @editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring transaction'**
  String get editRecurring;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get repeat;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @nextDate.
  ///
  /// In en, this message translates to:
  /// **'Next date'**
  String get nextDate;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptions;

  /// No description provided for @perYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} per year'**
  String perYear(String amount);

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me on the day'**
  String get remindMe;

  /// No description provided for @remindHint.
  ///
  /// In en, this message translates to:
  /// **'Around 09:00. The system may deliver it later.'**
  String get remindHint;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @pausedArchived.
  ///
  /// In en, this message translates to:
  /// **'Paused: account archived'**
  String get pausedArchived;

  /// No description provided for @activeRule.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeRule;

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'Next {date}'**
  String nextOn(String date);

  /// No description provided for @recurringHint.
  ///
  /// In en, this message translates to:
  /// **'Due transactions are recorded when you open Monetra.'**
  String get recurringHint;

  /// No description provided for @recordedN.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions recorded: {n}'**
  String recordedN(String n);

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Monetra. Allow them in system settings.'**
  String get notificationsDenied;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is due today'**
  String reminderTitle(String name);

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Open Monetra to record it.'**
  String get reminderBody;

  /// No description provided for @reminderChannel.
  ///
  /// In en, this message translates to:
  /// **'Recurring reminders'**
  String get reminderChannel;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockHint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or screen lock. Data on the device is not separately encrypted.'**
  String get appLockHint;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Monetra'**
  String get unlockReason;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Monetra is locked'**
  String get locked;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint, face or screen lock is set up. Add one in system settings.'**
  String get authUnavailable;

  /// No description provided for @authLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get authLockedOut;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify your identity.'**
  String get authFailed;

  /// No description provided for @authCancelled.
  ///
  /// In en, this message translates to:
  /// **'Authentication was cancelled.'**
  String get authCancelled;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports and export'**
  String get reports;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export transactions (CSV)'**
  String get exportCsv;

  /// No description provided for @exportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Full history in original currencies'**
  String get exportCsvHint;

  /// No description provided for @monthlyPdf.
  ///
  /// In en, this message translates to:
  /// **'Monthly report (PDF)'**
  String get monthlyPdf;

  /// No description provided for @monthlyPdfHint.
  ///
  /// In en, this message translates to:
  /// **'One section per currency'**
  String get monthlyPdfHint;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'The report could not be created.'**
  String get exportFailed;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly financial report'**
  String get reportTitle;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity in this month.'**
  String get reportEmpty;

  /// No description provided for @budgetSummary.
  ///
  /// In en, this message translates to:
  /// **'Budget summary'**
  String get budgetSummary;

  /// No description provided for @limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get limit;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @transferOut.
  ///
  /// In en, this message translates to:
  /// **'Transfer out'**
  String get transferOut;

  /// No description provided for @transferIn.
  ///
  /// In en, this message translates to:
  /// **'Transfer in'**
  String get transferIn;

  /// No description provided for @transferId.
  ///
  /// In en, this message translates to:
  /// **'Transfer ID'**
  String get transferId;

  /// No description provided for @reportFooter.
  ///
  /// In en, this message translates to:
  /// **'Transfers are excluded. Currencies are never combined.'**
  String get reportFooter;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get backup;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, manual backup with Firebase'**
  String get backupHint;

  /// No description provided for @backupDisabled.
  ///
  /// In en, this message translates to:
  /// **'This build has no Firebase configuration. Everything else works without it.'**
  String get backupDisabled;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get invalidPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check your details and connection.'**
  String get signInFailed;

  /// No description provided for @backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backUpNow;

  /// No description provided for @backUpNowHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces your previous cloud backup'**
  String get backUpNowHint;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackup;

  /// No description provided for @restoreHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces all financial data on this device'**
  String get restoreHint;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace local data?'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'The backup from {date} holds {accounts} accounts and {txns} transactions. It will replace everything on this device.'**
  String restoreBody(String date, String accounts, String txns);

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup completed'**
  String get backupDone;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @noBackup.
  ///
  /// In en, this message translates to:
  /// **'No backup found for this account.'**
  String get noBackup;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'The backup is damaged or from an incompatible version. Nothing was changed.'**
  String get backupInvalid;

  /// No description provided for @cloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the backup service.'**
  String get cloudFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
