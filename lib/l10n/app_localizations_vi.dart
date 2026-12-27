// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Pouchy';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navWallets => 'Ví & Hũ';

  @override
  String get navReports => 'Báo cáo';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get quickAddLabel => 'Nhập nhanh';

  @override
  String get safeToSpendToday => 'Hôm nay còn tiêu được';

  @override
  String get privacyToggleTooltip => 'Ẩn hoặc hiện số dư';

  @override
  String get comingSoonPlaceholder => 'Phân hệ sẵn sàng triển khai';
}
