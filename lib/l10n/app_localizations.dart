import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'Pouchy'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get navWallets;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @quickAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAddLabel;

  /// No description provided for @safeToSpendToday.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend today'**
  String get safeToSpendToday;

  /// No description provided for @privacyToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle balance visibility'**
  String get privacyToggleTooltip;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pouchy'**
  String get onboardingTitle;

  /// No description provided for @onboardingPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your device. No bank linking. Back up periodically to avoid losing data when switching phones.'**
  String get onboardingPrivacyNotice;

  /// No description provided for @onboardingSelectPersona.
  ///
  /// In en, this message translates to:
  /// **'Choose your starter setup'**
  String get onboardingSelectPersona;

  /// No description provided for @personaStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get personaStudentTitle;

  /// No description provided for @personaStudentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly-friendly view, rent, food, and an emergency buffer jar.'**
  String get personaStudentSubtitle;

  /// No description provided for @personaOfficeTitle.
  ///
  /// In en, this message translates to:
  /// **'Office Worker (50/30/20)'**
  String get personaOfficeTitle;

  /// No description provided for @personaOfficeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-suggests 50% Needs, 30% Wants, 20% Savings from your monthly income.'**
  String get personaOfficeSubtitle;

  /// No description provided for @personaFreelancerTitle.
  ///
  /// In en, this message translates to:
  /// **'Freelancer'**
  String get personaFreelancerTitle;

  /// No description provided for @personaFreelancerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Project income, tools, and net cashflow focus.'**
  String get personaFreelancerSubtitle;

  /// No description provided for @onboardingIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected monthly income (VND)'**
  String get onboardingIncomeLabel;

  /// No description provided for @onboardingBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending budget (VND)'**
  String get onboardingBudgetLabel;

  /// No description provided for @onboardingCycleDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle start day (1–31)'**
  String get onboardingCycleDayLabel;

  /// No description provided for @onboardingSplitPreview.
  ///
  /// In en, this message translates to:
  /// **'Suggested spending budget (80%): {amount}'**
  String onboardingSplitPreview(String amount);

  /// No description provided for @onboardingSplitDetail.
  ///
  /// In en, this message translates to:
  /// **'Needs: {needs} · Wants: {wants} · Savings: {savings}'**
  String onboardingSplitDetail(String needs, String wants, String savings);

  /// No description provided for @onboardingStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start using Pouchy'**
  String get onboardingStartButton;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingPrivacyCompact.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on-device · No bank linking'**
  String get onboardingPrivacyCompact;

  /// No description provided for @homeJarQuickDeposit.
  ///
  /// In en, this message translates to:
  /// **'+ Top up'**
  String get homeJarQuickDeposit;

  /// No description provided for @jarDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to savings jar'**
  String get jarDepositTitle;

  /// No description provided for @jarDepositCountsBudget.
  ///
  /// In en, this message translates to:
  /// **'Count toward today\'\'s budget'**
  String get jarDepositCountsBudget;

  /// No description provided for @walletsTotalAvailable.
  ///
  /// In en, this message translates to:
  /// **'Total available balance'**
  String get walletsTotalAvailable;

  /// No description provided for @walletDetailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance breakdown'**
  String get walletDetailSubtitle;

  /// No description provided for @reportsAddFirstTx.
  ///
  /// In en, this message translates to:
  /// **'Log your first transaction'**
  String get reportsAddFirstTx;

  /// No description provided for @settingsSecurityAction.
  ///
  /// In en, this message translates to:
  /// **'Security details'**
  String get settingsSecurityAction;

  /// No description provided for @settingsSecuritySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'On-device security'**
  String get settingsSecuritySheetTitle;

  /// No description provided for @settingsSecuritySheetBody.
  ///
  /// In en, this message translates to:
  /// **'Your financial data is encrypted with AES-256 (SQLite3MultipleCiphers) using a device-only key stored in Android Keystore / iOS Keychain. Pouchy never links banks, reads SMS, or uploads data to third-party servers.'**
  String get settingsSecuritySheetBody;

  /// No description provided for @onboardingCycleDay1.
  ///
  /// In en, this message translates to:
  /// **'Day 1 (Start of month)'**
  String get onboardingCycleDay1;

  /// No description provided for @onboardingCycleDay5.
  ///
  /// In en, this message translates to:
  /// **'Day 5 (Payday)'**
  String get onboardingCycleDay5;

  /// No description provided for @onboardingCycleDay15.
  ///
  /// In en, this message translates to:
  /// **'Day 15 (Mid-month)'**
  String get onboardingCycleDay15;

  /// No description provided for @onboardingCycleDayCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get onboardingCycleDayCustom;

  /// No description provided for @onboardingCycleDayPicked.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String onboardingCycleDayPicked(int day);

  /// No description provided for @onboardingCycleDaySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose cycle start day'**
  String get onboardingCycleDaySheetTitle;

  /// No description provided for @onboardingCycleDayMonthly.
  ///
  /// In en, this message translates to:
  /// **'Day {day} every month'**
  String onboardingCycleDayMonthly(int day);

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @viewAllAction.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllAction;

  /// No description provided for @validationInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid positive amount'**
  String get validationInvalidAmount;

  /// No description provided for @currencySymbolVnd.
  ///
  /// In en, this message translates to:
  /// **'đ'**
  String get currencySymbolVnd;

  /// No description provided for @amountMillionShort.
  ///
  /// In en, this message translates to:
  /// **'{count}M'**
  String amountMillionShort(int count);

  /// No description provided for @txQuickMultiplyThousand.
  ///
  /// In en, this message translates to:
  /// **'000'**
  String get txQuickMultiplyThousand;

  /// No description provided for @txQuickAddThousand.
  ///
  /// In en, this message translates to:
  /// **'+{count}k'**
  String txQuickAddThousand(int count);

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'{appName} v{version}'**
  String appVersionLabel(String appName, String version);

  /// No description provided for @homeSetupCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your Pouchy notebook'**
  String get homeSetupCtaTitle;

  /// No description provided for @homeSetupCtaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a starter template and monthly budget in 10 seconds.'**
  String get homeSetupCtaSubtitle;

  /// No description provided for @homeSetupCtaButton.
  ///
  /// In en, this message translates to:
  /// **'Start setup'**
  String get homeSetupCtaButton;

  /// No description provided for @homeRemainingDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days left in cycle'**
  String homeRemainingDays(int days);

  /// No description provided for @homeCycleProgress.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} / {budget}'**
  String homeCycleProgress(String spent, String budget);

  /// No description provided for @homeOverToday.
  ///
  /// In en, this message translates to:
  /// **'Over today\'\'s limit by {amount}'**
  String homeOverToday(String amount);

  /// No description provided for @homeProjectedOverCycle.
  ///
  /// In en, this message translates to:
  /// **'Projected over cycle by {amount}'**
  String homeProjectedOverCycle(String amount);

  /// No description provided for @homeOverCycle.
  ///
  /// In en, this message translates to:
  /// **'Over cycle budget by {amount}'**
  String homeOverCycle(String amount);

  /// No description provided for @homeQuickPresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'1-Tap Presets'**
  String get homeQuickPresetsTitle;

  /// No description provided for @homeJarsProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings Jars Progress'**
  String get homeJarsProgressTitle;

  /// No description provided for @homeRecentTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get homeRecentTransactionsTitle;

  /// No description provided for @homeNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. Tap + or a preset above to log in 3 seconds.'**
  String get homeNoTransactions;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @txTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txTypeAll;

  /// No description provided for @txTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txTypeExpense;

  /// No description provided for @txTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txTypeIncome;

  /// No description provided for @txTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txTypeTransfer;

  /// No description provided for @txTypeJarDeposit.
  ///
  /// In en, this message translates to:
  /// **'Jar deposit'**
  String get txTypeJarDeposit;

  /// No description provided for @txTypeJarWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Jar withdraw'**
  String get txTypeJarWithdraw;

  /// No description provided for @txAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (VND)'**
  String get txAmountLabel;

  /// No description provided for @txNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get txNoteLabel;

  /// No description provided for @txWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get txWalletLabel;

  /// No description provided for @txToWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination wallet'**
  String get txToWalletLabel;

  /// No description provided for @txCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txCategoryLabel;

  /// No description provided for @txDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction date'**
  String get txDateLabel;

  /// No description provided for @txDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get txDateToday;

  /// No description provided for @txDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get txDateYesterday;

  /// No description provided for @txDateOther.
  ///
  /// In en, this message translates to:
  /// **'Pick date...'**
  String get txDateOther;

  /// No description provided for @txEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEditTitle;

  /// No description provided for @txDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm delete'**
  String get txDeleteConfirmTitle;

  /// No description provided for @txDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction?'**
  String get txDeleteConfirmMessage;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories...'**
  String get historySearchHint;

  /// No description provided for @historyFilterCurrentCycle.
  ///
  /// In en, this message translates to:
  /// **'This cycle'**
  String get historyFilterCurrentCycle;

  /// No description provided for @historyFilterAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get historyFilterAllTime;

  /// No description provided for @historyFilterAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get historyFilterAllCategories;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'No transactions match your current filters.'**
  String get historyEmptySearch;

  /// No description provided for @walletsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Virtual Wallets'**
  String get walletsSectionTitle;

  /// No description provided for @jarsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings Jars'**
  String get jarsSectionTitle;

  /// No description provided for @walletRealBalance.
  ///
  /// In en, this message translates to:
  /// **'Real'**
  String get walletRealBalance;

  /// No description provided for @walletReservedBalance.
  ///
  /// In en, this message translates to:
  /// **'In Jars'**
  String get walletReservedBalance;

  /// No description provided for @walletAvailableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get walletAvailableBalance;

  /// No description provided for @walletCheckinAction.
  ///
  /// In en, this message translates to:
  /// **'Balance check-in'**
  String get walletCheckinAction;

  /// No description provided for @walletCheckinTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance check-in: {wallet}'**
  String walletCheckinTitle(String wallet);

  /// No description provided for @walletCheckinLedgerLabel.
  ///
  /// In en, this message translates to:
  /// **'Current ledger real balance'**
  String get walletCheckinLedgerLabel;

  /// No description provided for @walletCheckinActualLabel.
  ///
  /// In en, this message translates to:
  /// **'Actual balance right now (VND)'**
  String get walletCheckinActualLabel;

  /// No description provided for @walletCheckinMatched.
  ///
  /// In en, this message translates to:
  /// **'Matches ledger — checkpoint will be recorded with no adjustment.'**
  String get walletCheckinMatched;

  /// No description provided for @walletCheckinFirstNotice.
  ///
  /// In en, this message translates to:
  /// **'First check-in adjusts balance only (no fake expenses).'**
  String get walletCheckinFirstNotice;

  /// No description provided for @walletCheckinOptionBundled.
  ///
  /// In en, this message translates to:
  /// **'Record as bundled daily expense'**
  String get walletCheckinOptionBundled;

  /// No description provided for @walletCheckinOptionAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance only (excluded from reports)'**
  String get walletCheckinOptionAdjust;

  /// No description provided for @walletCheckinOptionIncome.
  ///
  /// In en, this message translates to:
  /// **'Record as forgotten income'**
  String get walletCheckinOptionIncome;

  /// No description provided for @walletCheckinSaved.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance checked in!'**
  String get walletCheckinSaved;

  /// No description provided for @subscriptionsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixed Bills & Subscriptions'**
  String get subscriptionsSectionTitle;

  /// No description provided for @subscriptionsAddAction.
  ///
  /// In en, this message translates to:
  /// **'+ Add bill'**
  String get subscriptionsAddAction;

  /// No description provided for @subscriptionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recurring bills yet. Add rent, Netflix, or 4G to reserve them automatically.'**
  String get subscriptionsEmpty;

  /// No description provided for @subscriptionsConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm paid'**
  String get subscriptionsConfirmAction;

  /// No description provided for @subscriptionsSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get subscriptionsSkipAction;

  /// No description provided for @subscriptionsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add recurring bill'**
  String get subscriptionsAddTitle;

  /// No description provided for @subscriptionsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Service / Bill name'**
  String get subscriptionsNameLabel;

  /// No description provided for @subscriptionsDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing day (1–31)'**
  String get subscriptionsDayLabel;

  /// No description provided for @subscriptionsSaved.
  ///
  /// In en, this message translates to:
  /// **'Recurring bill added!'**
  String get subscriptionsSaved;

  /// No description provided for @jarProgressTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {target}'**
  String jarProgressTarget(String target);

  /// No description provided for @reportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No report data yet'**
  String get reportsEmptyTitle;

  /// No description provided for @reportsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Log transactions to view spending breakdown and 50/30/20 budget allocation.'**
  String get reportsEmptyMessage;

  /// No description provided for @reportsTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get reportsTotalIncome;

  /// No description provided for @reportsTotalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get reportsTotalExpense;

  /// No description provided for @reportsNetCashflow.
  ///
  /// In en, this message translates to:
  /// **'Net Cashflow'**
  String get reportsNetCashflow;

  /// No description provided for @reportsBudgetProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Budget Progress'**
  String get reportsBudgetProgressTitle;

  /// No description provided for @reportsBudgetUsedPct.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of cycle budget used'**
  String reportsBudgetUsedPct(int pct);

  /// No description provided for @reportsBucketSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Actual 50 / 30 / 20 Split'**
  String get reportsBucketSectionTitle;

  /// No description provided for @reportsBucketSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Calculated from Needs, Wants, and Savings Jar deposits in this cycle'**
  String get reportsBucketSectionSubtitle;

  /// No description provided for @reportsBucketNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs (50%)'**
  String get reportsBucketNeeds;

  /// No description provided for @reportsBucketNeedsDesc.
  ///
  /// In en, this message translates to:
  /// **'Housing, food, bills, transport'**
  String get reportsBucketNeedsDesc;

  /// No description provided for @reportsBucketWants.
  ///
  /// In en, this message translates to:
  /// **'Wants (30%)'**
  String get reportsBucketWants;

  /// No description provided for @reportsBucketWantsDesc.
  ///
  /// In en, this message translates to:
  /// **'Coffee, dining out, leisure, shopping'**
  String get reportsBucketWantsDesc;

  /// No description provided for @reportsBucketSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings & Jars (20%)'**
  String get reportsBucketSavings;

  /// No description provided for @reportsBucketSavingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Piggy drops and emergency jars'**
  String get reportsBucketSavingsDesc;

  /// No description provided for @reportsCategorySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get reportsCategorySectionTitle;

  /// No description provided for @reportsCategorySectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Top spending categories in this cycle'**
  String get reportsCategorySectionSubtitle;

  /// No description provided for @reportsCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expense categories recorded in this cycle yet.'**
  String get reportsCategoryEmpty;

  /// No description provided for @reportsTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Income / Expense Trend'**
  String get reportsTrendTitle;

  /// No description provided for @reportsTrendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily cashflow comparison across active days'**
  String get reportsTrendSubtitle;

  /// No description provided for @settingsSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'100% On-Device Storage'**
  String get settingsSecurityTitle;

  /// No description provided for @settingsSecurityDesc.
  ///
  /// In en, this message translates to:
  /// **'AES-256 encrypted (SQLite3MultipleCiphers). No bank linking.'**
  String get settingsSecurityDesc;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize light/dark mode and display language'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsThemeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get settingsThemeModeLabel;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsCycleSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle & Budget'**
  String get settingsCycleSectionTitle;

  /// No description provided for @settingsCycleSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust your monthly budget or cycle start day'**
  String get settingsCycleSectionSubtitle;

  /// No description provided for @settingsEditCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit budget & cycle start day'**
  String get settingsEditCycleTitle;

  /// No description provided for @settingsEditCycleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Current cycle starts on day {day}'**
  String settingsEditCycleSubtitle(int day);

  /// No description provided for @settingsRerunOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Change starter template (Onboarding)'**
  String get settingsRerunOnboardingTitle;

  /// No description provided for @settingsRerunOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Re-select Student, Office 50/30/20, or Freelancer setup.'**
  String get settingsRerunOnboardingSubtitle;

  /// No description provided for @settingsBackupSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Security & Local Backup'**
  String get settingsBackupSectionTitle;

  /// No description provided for @settingsBackupSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export and restore portable .pouchy backups across any OS'**
  String get settingsBackupSectionSubtitle;

  /// No description provided for @settingsLastBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet — export a .pouchy file to keep your data safe'**
  String get settingsLastBackupNever;

  /// No description provided for @settingsLastBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsLastBackupAt(String date);

  /// No description provided for @settingsExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export encrypted backup (.pouchy)'**
  String get settingsExportTitle;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Password-protected E2EE file usable on Android, iOS, and Desktop.'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsExportJsonTitle.
  ///
  /// In en, this message translates to:
  /// **'Export plain JSON (unencrypted)'**
  String get settingsExportJsonTitle;

  /// No description provided for @settingsExportJsonWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted JSON warning'**
  String get settingsExportJsonWarningTitle;

  /// No description provided for @settingsExportJsonWarningBody.
  ///
  /// In en, this message translates to:
  /// **'This JSON file is NOT encrypted — anyone with the file can read your spending data. Store it safely or use .pouchy instead.'**
  String get settingsExportJsonWarningBody;

  /// No description provided for @settingsExportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export transactions CSV (Excel / Sheets)'**
  String get settingsExportCsvTitle;

  /// No description provided for @settingsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup (.pouchy / .json)'**
  String get settingsImportTitle;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a backup file with atomic rollback safety.'**
  String get settingsImportSubtitle;

  /// No description provided for @settingsBackupPasswordExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Set backup password'**
  String get settingsBackupPasswordExportTitle;

  /// No description provided for @settingsBackupPasswordImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter backup password'**
  String get settingsBackupPasswordImportTitle;

  /// No description provided for @settingsBackupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get settingsBackupPasswordHint;

  /// No description provided for @settingsBackupPasswordConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get settingsBackupPasswordConfirmHint;

  /// No description provided for @settingsBackupPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty'**
  String get settingsBackupPasswordEmpty;

  /// No description provided for @settingsBackupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get settingsBackupPasswordMismatch;

  /// No description provided for @settingsImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore data'**
  String get settingsImportConfirmTitle;

  /// No description provided for @settingsImportConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This replaces current local data with the backup file. Continue?'**
  String get settingsImportConfirmMessage;

  /// No description provided for @settingsImportConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsImportConfirmAction;

  /// No description provided for @settingsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully:\n{path}'**
  String settingsExportSuccess(String path);

  /// No description provided for @settingsExportError.
  ///
  /// In en, this message translates to:
  /// **'Backup export failed: {error}'**
  String settingsExportError(String error);

  /// No description provided for @settingsImportNoFile.
  ///
  /// In en, this message translates to:
  /// **'No backup file selected.'**
  String get settingsImportNoFile;

  /// No description provided for @settingsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully!'**
  String get settingsImportSuccess;

  /// No description provided for @settingsImportWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password or corrupted .pouchy file.'**
  String get settingsImportWrongPassword;

  /// No description provided for @settingsImportInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Selected file is not a valid Pouchy backup.'**
  String get settingsImportInvalidFormat;

  /// No description provided for @settingsImportUnsupportedVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by a newer version of Pouchy.'**
  String get settingsImportUnsupportedVersion;

  /// No description provided for @settingsImportError.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String settingsImportError(String error);

  /// No description provided for @settingsCycleSaved.
  ///
  /// In en, this message translates to:
  /// **'Budget cycle updated!'**
  String get settingsCycleSaved;

  /// No description provided for @securityAppLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock (6-digit PIN)'**
  String get securityAppLockTitle;

  /// No description provided for @securityBiometricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get securityBiometricsTitle;

  /// No description provided for @securityPinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set 6-digit PIN'**
  String get securityPinSetupTitle;

  /// No description provided for @securityPinVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter current PIN'**
  String get securityPinVerifyTitle;

  /// No description provided for @securityPinHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit PIN'**
  String get securityPinHint;

  /// No description provided for @securityPinConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm 6-digit PIN'**
  String get securityPinConfirmHint;

  /// No description provided for @securityPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'PIN must be exactly 6 digits'**
  String get securityPinInvalid;

  /// No description provided for @securityPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get securityPinMismatch;

  /// No description provided for @securityPinWrong.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Try again.'**
  String get securityPinWrong;

  /// No description provided for @securityPinEnabled.
  ///
  /// In en, this message translates to:
  /// **'App PIN lock enabled!'**
  String get securityPinEnabled;

  /// No description provided for @securityPinDisabled.
  ///
  /// In en, this message translates to:
  /// **'App PIN lock disabled.'**
  String get securityPinDisabled;

  /// No description provided for @securityUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pouchy'**
  String get securityUnlockTitle;

  /// No description provided for @securityUnlockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock Pouchy'**
  String get securityUnlockBiometricReason;

  /// No description provided for @securityUnlockBiometricButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Biometrics'**
  String get securityUnlockBiometricButton;

  /// No description provided for @securityForgotPinButton.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get securityForgotPinButton;

  /// No description provided for @securityForgotPinBioReset.
  ///
  /// In en, this message translates to:
  /// **'Verify biometrics to reset PIN with zero data loss'**
  String get securityForgotPinBioReset;

  /// No description provided for @securityForgotPinWipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Wipe local data & reset PIN?'**
  String get securityForgotPinWipeTitle;

  /// No description provided for @securityForgotPinWipeBody.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock is off, so resetting PIN requires wiping local data on this device. You can restore from your .pouchy backup afterwards.'**
  String get securityForgotPinWipeBody;

  /// No description provided for @securityForgotPinWipeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Wipe & Reset PIN'**
  String get securityForgotPinWipeConfirm;

  /// No description provided for @securityBackupReminderNever.
  ///
  /// In en, this message translates to:
  /// **'You have not backed up in {days} days. Export a .pouchy file now to protect your data.'**
  String securityBackupReminderNever(int days);

  /// No description provided for @securityBackupReminderStale.
  ///
  /// In en, this message translates to:
  /// **'Last backup was {days} days ago. Export a fresh .pouchy backup soon.'**
  String securityBackupReminderStale(int days);

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Calm saving · Effortless tracking'**
  String get splashTagline;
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
