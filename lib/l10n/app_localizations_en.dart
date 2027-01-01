// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Pouchy';

  @override
  String get navHome => 'Home';

  @override
  String get navWallets => 'Wallets';

  @override
  String get navReports => 'Reports';

  @override
  String get navSettings => 'Settings';

  @override
  String get quickAddLabel => 'Quick Add';

  @override
  String get safeToSpendToday => 'Safe to spend today';

  @override
  String get privacyToggleTooltip => 'Toggle balance visibility';

  @override
  String get onboardingTitle => 'Welcome to Pouchy';

  @override
  String get onboardingPrivacyNotice =>
      'Your data stays on your device. No bank linking. Back up periodically to avoid losing data when switching phones.';

  @override
  String get onboardingSelectPersona => 'Choose your starter setup';

  @override
  String get personaStudentTitle => 'Student';

  @override
  String get personaStudentSubtitle =>
      'Weekly-friendly view, rent, food, and an emergency buffer jar.';

  @override
  String get personaOfficeTitle => 'Office Worker (50/30/20)';

  @override
  String get personaOfficeSubtitle =>
      'Auto-suggests 50% Needs, 30% Wants, 20% Savings from your monthly income.';

  @override
  String get personaFreelancerTitle => 'Freelancer';

  @override
  String get personaFreelancerSubtitle =>
      'Project income, tools, and net cashflow focus.';

  @override
  String get onboardingIncomeLabel => 'Expected monthly income (VND)';

  @override
  String get onboardingBudgetLabel => 'Monthly spending budget (VND)';

  @override
  String get onboardingCycleDayLabel => 'Cycle start day (1–31)';

  @override
  String onboardingSplitPreview(String amount) {
    return 'Suggested spending budget (80%): $amount';
  }

  @override
  String onboardingSplitDetail(String needs, String wants, String savings) {
    return 'Needs: $needs · Wants: $wants · Savings: $savings';
  }

  @override
  String get onboardingStartButton => 'Start using Pouchy';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingPrivacyCompact =>
      'Encrypted on-device · No bank linking';

  @override
  String get homeJarQuickDeposit => '+ Top up';

  @override
  String get jarDepositTitle => 'Add to savings jar';

  @override
  String get jarDepositCountsBudget => 'Count toward today\'s budget';

  @override
  String get walletsTotalAvailable => 'Total available balance';

  @override
  String get walletDetailSubtitle => 'Wallet balance breakdown';

  @override
  String get reportsAddFirstTx => 'Log your first transaction';

  @override
  String get settingsSecurityAction => 'Security details';

  @override
  String get settingsSecuritySheetTitle => 'On-device security';

  @override
  String get settingsSecuritySheetBody =>
      'Your financial data is encrypted with AES-256 (SQLite3MultipleCiphers) using a device-only key stored in Android Keystore / iOS Keychain. Pouchy never links banks, reads SMS, or uploads data to third-party servers.';

  @override
  String get onboardingCycleDay1 => 'Day 1 (Start of month)';

  @override
  String get onboardingCycleDay5 => 'Day 5 (Payday)';

  @override
  String get onboardingCycleDay15 => 'Day 15 (Mid-month)';

  @override
  String get onboardingCycleDayCustom => 'Custom...';

  @override
  String onboardingCycleDayPicked(int day) {
    return 'Day $day';
  }

  @override
  String get onboardingCycleDaySheetTitle => 'Choose cycle start day';

  @override
  String onboardingCycleDayMonthly(int day) {
    return 'Day $day every month';
  }

  @override
  String get confirmAction => 'Confirm';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get retryAction => 'Retry';

  @override
  String get viewAllAction => 'View all';

  @override
  String get validationInvalidAmount => 'Please enter a valid positive amount';

  @override
  String get currencySymbolVnd => 'đ';

  @override
  String amountMillionShort(int count) {
    return '${count}M';
  }

  @override
  String get txQuickMultiplyThousand => '000';

  @override
  String txQuickAddThousand(int count) {
    return '+${count}k';
  }

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String appVersionLabel(String appName, String version) {
    return '$appName v$version';
  }

  @override
  String get homeSetupCtaTitle => 'Set up your Pouchy notebook';

  @override
  String get homeSetupCtaSubtitle =>
      'Choose a starter template and monthly budget in 10 seconds.';

  @override
  String get homeSetupCtaButton => 'Start setup';

  @override
  String homeRemainingDays(int days) {
    return '$days days left in cycle';
  }

  @override
  String homeCycleProgress(String spent, String budget) {
    return 'Spent $spent / $budget';
  }

  @override
  String homeOverToday(String amount) {
    return 'Over today\'s limit by $amount';
  }

  @override
  String homeProjectedOverCycle(String amount) {
    return 'Projected over cycle by $amount';
  }

  @override
  String homeOverCycle(String amount) {
    return 'Over cycle budget by $amount';
  }

  @override
  String get homeQuickPresetsTitle => '1-Tap Presets';

  @override
  String get homeJarsProgressTitle => 'Savings Jars Progress';

  @override
  String get homeRecentTransactionsTitle => 'Recent transactions';

  @override
  String get homeNoTransactions =>
      'No transactions yet. Tap + or a preset above to log in 3 seconds.';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get undoAction => 'Undo';

  @override
  String get txTypeAll => 'All';

  @override
  String get txTypeExpense => 'Expense';

  @override
  String get txTypeIncome => 'Income';

  @override
  String get txTypeTransfer => 'Transfer';

  @override
  String get txTypeJarDeposit => 'Jar deposit';

  @override
  String get txTypeJarWithdraw => 'Jar withdraw';

  @override
  String get txAmountLabel => 'Amount (VND)';

  @override
  String get txNoteLabel => 'Note (optional)';

  @override
  String get txWalletLabel => 'Wallet';

  @override
  String get txToWalletLabel => 'Destination wallet';

  @override
  String get txCategoryLabel => 'Category';

  @override
  String get txDateLabel => 'Transaction date';

  @override
  String get txDateToday => 'Today';

  @override
  String get txDateYesterday => 'Yesterday';

  @override
  String get txDateOther => 'Pick date...';

  @override
  String get txEditTitle => 'Edit transaction';

  @override
  String get txDeleteConfirmTitle => 'Confirm delete';

  @override
  String get txDeleteConfirmMessage =>
      'Are you sure you want to delete this transaction?';

  @override
  String get saveButton => 'Save';

  @override
  String get historySearchHint => 'Search notes, categories...';

  @override
  String get historyFilterCurrentCycle => 'This cycle';

  @override
  String get historyFilterAllTime => 'All time';

  @override
  String get historyFilterAllCategories => 'All categories';

  @override
  String get historyEmptyTitle => 'No transactions';

  @override
  String get historyEmptySearch =>
      'No transactions match your current filters.';

  @override
  String get walletsSectionTitle => 'Virtual Wallets';

  @override
  String get jarsSectionTitle => 'Savings Jars';

  @override
  String get walletRealBalance => 'Real';

  @override
  String get walletReservedBalance => 'In Jars';

  @override
  String get walletAvailableBalance => 'Available';

  @override
  String get walletCheckinAction => 'Balance check-in';

  @override
  String walletCheckinTitle(String wallet) {
    return 'Balance check-in: $wallet';
  }

  @override
  String get walletCheckinLedgerLabel => 'Current ledger real balance';

  @override
  String get walletCheckinActualLabel => 'Actual balance right now (VND)';

  @override
  String get walletCheckinMatched =>
      'Matches ledger — checkpoint will be recorded with no adjustment.';

  @override
  String get walletCheckinFirstNotice =>
      'First check-in adjusts balance only (no fake expenses).';

  @override
  String get walletCheckinOptionBundled => 'Record as bundled daily expense';

  @override
  String get walletCheckinOptionAdjust =>
      'Adjust balance only (excluded from reports)';

  @override
  String get walletCheckinOptionIncome => 'Record as forgotten income';

  @override
  String get walletCheckinSaved => 'Wallet balance checked in!';

  @override
  String get subscriptionsSectionTitle => 'Fixed Bills & Subscriptions';

  @override
  String get subscriptionsAddAction => '+ Add bill';

  @override
  String get subscriptionsEmpty =>
      'No recurring bills yet. Add rent, Netflix, or 4G to reserve them automatically.';

  @override
  String get subscriptionsConfirmAction => 'Confirm paid';

  @override
  String get subscriptionsSkipAction => 'Skip';

  @override
  String get subscriptionsAddTitle => 'Add recurring bill';

  @override
  String get subscriptionsNameLabel => 'Service / Bill name';

  @override
  String get subscriptionsDayLabel => 'Billing day (1–31)';

  @override
  String get subscriptionsSaved => 'Recurring bill added!';

  @override
  String jarProgressTarget(String target) {
    return 'Target $target';
  }

  @override
  String get reportsEmptyTitle => 'No report data yet';

  @override
  String get reportsEmptyMessage =>
      'Log transactions to view spending breakdown and 50/30/20 budget allocation.';

  @override
  String get reportsTotalIncome => 'Total Income';

  @override
  String get reportsTotalExpense => 'Total Expense';

  @override
  String get reportsNetCashflow => 'Net Cashflow';

  @override
  String get reportsBudgetProgressTitle => 'Cycle Budget Progress';

  @override
  String reportsBudgetUsedPct(int pct) {
    return '$pct% of cycle budget used';
  }

  @override
  String get reportsBucketSectionTitle => 'Actual 50 / 30 / 20 Split';

  @override
  String get reportsBucketSectionSubtitle =>
      'Calculated from Needs, Wants, and Savings Jar deposits in this cycle';

  @override
  String get reportsBucketNeeds => 'Needs (50%)';

  @override
  String get reportsBucketNeedsDesc => 'Housing, food, bills, transport';

  @override
  String get reportsBucketWants => 'Wants (30%)';

  @override
  String get reportsBucketWantsDesc => 'Coffee, dining out, leisure, shopping';

  @override
  String get reportsBucketSavings => 'Savings & Jars (20%)';

  @override
  String get reportsBucketSavingsDesc => 'Piggy drops and emergency jars';

  @override
  String get reportsCategorySectionTitle => 'Spending by Category';

  @override
  String get reportsCategorySectionSubtitle =>
      'Top spending categories in this cycle';

  @override
  String get reportsCategoryEmpty =>
      'No expense categories recorded in this cycle yet.';

  @override
  String get reportsTrendTitle => 'Recent Income / Expense Trend';

  @override
  String get reportsTrendSubtitle =>
      'Daily cashflow comparison across active days';

  @override
  String get settingsSecurityTitle => '100% On-Device Storage';

  @override
  String get settingsSecurityDesc =>
      'AES-256 encrypted (SQLite3MultipleCiphers). No bank linking.';

  @override
  String get settingsAppearanceTitle => 'Appearance & Language';

  @override
  String get settingsAppearanceSubtitle =>
      'Customize light/dark mode and display language';

  @override
  String get settingsThemeModeLabel => 'Theme mode';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsCycleSectionTitle => 'Cycle & Budget';

  @override
  String get settingsCycleSectionSubtitle =>
      'Adjust your monthly budget or cycle start day';

  @override
  String get settingsEditCycleTitle => 'Edit budget & cycle start day';

  @override
  String settingsEditCycleSubtitle(int day) {
    return 'Current cycle starts on day $day';
  }

  @override
  String get settingsRerunOnboardingTitle =>
      'Change starter template (Onboarding)';

  @override
  String get settingsRerunOnboardingSubtitle =>
      'Re-select Student, Office 50/30/20, or Freelancer setup.';

  @override
  String get settingsBackupSectionTitle => 'Security & Local Backup';

  @override
  String get settingsBackupSectionSubtitle =>
      'Export and restore portable .pouchy backups across any OS';

  @override
  String get settingsLastBackupNever =>
      'Not backed up yet — export a .pouchy file to keep your data safe';

  @override
  String settingsLastBackupAt(String date) {
    return 'Last backup: $date';
  }

  @override
  String get settingsExportTitle => 'Export encrypted backup (.pouchy)';

  @override
  String get settingsExportSubtitle =>
      'Password-protected E2EE file usable on Android, iOS, and Desktop.';

  @override
  String get settingsExportJsonTitle => 'Export plain JSON (unencrypted)';

  @override
  String get settingsExportJsonWarningTitle => 'Unencrypted JSON warning';

  @override
  String get settingsExportJsonWarningBody =>
      'This JSON file is NOT encrypted — anyone with the file can read your spending data. Store it safely or use .pouchy instead.';

  @override
  String get settingsExportCsvTitle =>
      'Export transactions CSV (Excel / Sheets)';

  @override
  String get settingsImportTitle => 'Restore from backup (.pouchy / .json)';

  @override
  String get settingsImportSubtitle =>
      'Pick a backup file with atomic rollback safety.';

  @override
  String get settingsBackupPasswordExportTitle => 'Set backup password';

  @override
  String get settingsBackupPasswordImportTitle => 'Enter backup password';

  @override
  String get settingsBackupPasswordHint => 'Backup password';

  @override
  String get settingsBackupPasswordConfirmHint => 'Confirm password';

  @override
  String get settingsBackupPasswordEmpty => 'Password cannot be empty';

  @override
  String get settingsBackupPasswordMismatch => 'Passwords do not match';

  @override
  String get settingsImportConfirmTitle => 'Restore data';

  @override
  String get settingsImportConfirmMessage =>
      'This replaces current local data with the backup file. Continue?';

  @override
  String get settingsImportConfirmAction => 'Restore';

  @override
  String settingsExportSuccess(String path) {
    return 'Backup exported successfully:\n$path';
  }

  @override
  String settingsExportError(String error) {
    return 'Backup export failed: $error';
  }

  @override
  String get settingsImportNoFile => 'No backup file selected.';

  @override
  String get settingsImportSuccess => 'Data restored successfully!';

  @override
  String get settingsImportWrongPassword =>
      'Incorrect password or corrupted .pouchy file.';

  @override
  String get settingsImportInvalidFormat =>
      'Selected file is not a valid Pouchy backup.';

  @override
  String get settingsImportUnsupportedVersion =>
      'This backup was created by a newer version of Pouchy.';

  @override
  String settingsImportError(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get settingsCycleSaved => 'Budget cycle updated!';

  @override
  String get securityAppLockTitle => 'App lock (6-digit PIN)';

  @override
  String get securityBiometricsTitle => 'Biometric unlock';

  @override
  String get securityPinSetupTitle => 'Set 6-digit PIN';

  @override
  String get securityPinVerifyTitle => 'Enter current PIN';

  @override
  String get securityPinHint => '6-digit PIN';

  @override
  String get securityPinConfirmHint => 'Confirm 6-digit PIN';

  @override
  String get securityPinInvalid => 'PIN must be exactly 6 digits';

  @override
  String get securityPinMismatch => 'PINs do not match';

  @override
  String get securityPinWrong => 'Incorrect PIN. Try again.';

  @override
  String get securityPinEnabled => 'App PIN lock enabled!';

  @override
  String get securityPinDisabled => 'App PIN lock disabled.';

  @override
  String get securityUnlockTitle => 'Unlock Pouchy';

  @override
  String get securityUnlockBiometricReason => 'Authenticate to unlock Pouchy';

  @override
  String get securityUnlockBiometricButton => 'Unlock with Biometrics';

  @override
  String get securityForgotPinButton => 'Forgot PIN?';

  @override
  String get securityForgotPinBioReset =>
      'Verify biometrics to reset PIN with zero data loss';

  @override
  String get securityForgotPinWipeTitle => 'Wipe local data & reset PIN?';

  @override
  String get securityForgotPinWipeBody =>
      'Biometric unlock is off, so resetting PIN requires wiping local data on this device. You can restore from your .pouchy backup afterwards.';

  @override
  String get securityForgotPinWipeConfirm => 'Wipe & Reset PIN';

  @override
  String securityBackupReminderNever(int days) {
    return 'You have not backed up in $days days. Export a .pouchy file now to protect your data.';
  }

  @override
  String securityBackupReminderStale(int days) {
    return 'Last backup was $days days ago. Export a fresh .pouchy backup soon.';
  }

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get splashTagline => 'Calm saving · Effortless tracking';
}
