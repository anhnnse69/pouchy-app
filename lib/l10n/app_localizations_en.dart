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
  String get comingSoonPlaceholder => 'Module ready for implementation';
}
