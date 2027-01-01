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
  String get onboardingTitle => 'Chào mừng đến với Pouchy';

  @override
  String get onboardingPrivacyNotice =>
      'Dữ liệu lưu trên máy bạn. Không liên kết ngân hàng. Hãy sao lưu định kỳ để tránh mất dữ liệu khi đổi máy.';

  @override
  String get onboardingSelectPersona => 'Chọn bộ mẫu khởi tạo';

  @override
  String get personaStudentTitle => 'Sinh viên';

  @override
  String get personaStudentSubtitle =>
      'Có mức quy đổi theo tuần, tiền trọ, ăn uống và hũ dự phòng.';

  @override
  String get personaOfficeTitle => 'Dân văn phòng (50/30/20)';

  @override
  String get personaOfficeSubtitle =>
      'Tự gợi ý 50% Thiết yếu, 30% Mong muốn, 20% Tiết kiệm từ thu nhập.';

  @override
  String get personaFreelancerTitle => 'Người làm tự do (Freelancer)';

  @override
  String get personaFreelancerSubtitle =>
      'Theo dõi thu nhập dự án, công cụ và dòng tiền ròng.';

  @override
  String get onboardingIncomeLabel => 'Thu nhập tháng dự kiến (VND)';

  @override
  String get onboardingBudgetLabel => 'Ngân sách chi tiêu tháng (VND)';

  @override
  String get onboardingCycleDayLabel => 'Ngày bắt đầu chu kỳ (1–31)';

  @override
  String onboardingSplitPreview(String amount) {
    return 'Ngân sách chi tiêu gợi ý (80%): $amount';
  }

  @override
  String onboardingSplitDetail(String needs, String wants, String savings) {
    return 'Thiết yếu: $needs · Mong muốn: $wants · Tiết kiệm: $savings';
  }

  @override
  String get onboardingStartButton => 'Bắt đầu dùng Pouchy';

  @override
  String get onboardingGetStarted => 'Bắt đầu';

  @override
  String get onboardingPrivacyCompact =>
      'Lưu cục bộ mã hóa · Không liên kết ngân hàng';

  @override
  String get homeJarQuickDeposit => '+ Góp';

  @override
  String get jarDepositTitle => 'Góp vào ống heo';

  @override
  String get jarDepositCountsBudget => 'Trừ vào ngân sách hôm nay';

  @override
  String get walletsTotalAvailable => 'Tổng tài sản khả dụng';

  @override
  String get walletDetailSubtitle => 'Chi tiết số dư ví';

  @override
  String get reportsAddFirstTx => 'Ghi giao dịch đầu tiên';

  @override
  String get settingsSecurityAction => 'Chi tiết bảo mật';

  @override
  String get settingsSecuritySheetTitle => 'Bảo mật cục bộ trên máy';

  @override
  String get settingsSecuritySheetBody =>
      'Dữ liệu tài chính được mã hóa chuẩn AES-256 (SQLite3MultipleCiphers) với khóa riêng lưu trong Android Keystore / iOS Keychain. Pouchy không liên kết ngân hàng, không đọc SMS và không tải dữ liệu lên máy chủ bên thứ ba.';

  @override
  String get onboardingCycleDay1 => 'Ngày 1 (Đầu tháng)';

  @override
  String get onboardingCycleDay5 => 'Ngày 5 (Nhận lương)';

  @override
  String get onboardingCycleDay15 => 'Ngày 15 (Giữa tháng)';

  @override
  String get onboardingCycleDayCustom => 'Tùy chọn...';

  @override
  String onboardingCycleDayPicked(int day) {
    return 'Ngày $day';
  }

  @override
  String get onboardingCycleDaySheetTitle => 'Chọn ngày bắt đầu chu kỳ';

  @override
  String onboardingCycleDayMonthly(int day) {
    return 'Ngày $day hàng tháng';
  }

  @override
  String get confirmAction => 'Xác nhận';

  @override
  String get cancelAction => 'Hủy';

  @override
  String get deleteAction => 'Xóa';

  @override
  String get retryAction => 'Thử lại';

  @override
  String get viewAllAction => 'Xem tất cả';

  @override
  String get validationInvalidAmount => 'Vui lòng nhập số tiền hợp lệ (> 0)';

  @override
  String get currencySymbolVnd => 'đ';

  @override
  String amountMillionShort(int count) {
    return '${count}tr';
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
  String get homeSetupCtaTitle => 'Thiết lập sổ tay Pouchy của bạn';

  @override
  String get homeSetupCtaSubtitle =>
      'Chọn bộ mẫu và ngân sách tháng chỉ trong 10 giây.';

  @override
  String get homeSetupCtaButton => 'Bắt đầu thiết lập';

  @override
  String homeRemainingDays(int days) {
    return 'Còn $days ngày trong chu kỳ';
  }

  @override
  String homeCycleProgress(String spent, String budget) {
    return 'Đã dùng $spent / $budget';
  }

  @override
  String homeOverToday(String amount) {
    return 'Hôm nay vượt $amount';
  }

  @override
  String homeProjectedOverCycle(String amount) {
    return 'Dự kiến vượt chu kỳ $amount';
  }

  @override
  String homeOverCycle(String amount) {
    return 'Đã vượt ngân sách chu kỳ $amount';
  }

  @override
  String get homeQuickPresetsTitle => 'Thói quen 1 chạm';

  @override
  String get homeJarsProgressTitle => 'Tiến độ ống heo';

  @override
  String get homeRecentTransactionsTitle => 'Giao dịch gần đây';

  @override
  String get homeNoTransactions =>
      'Chưa có giao dịch nào. Bấm + hoặc nút thói quen ở trên để ghi nhanh.';

  @override
  String get transactionDeleted => 'Đã xóa giao dịch';

  @override
  String get undoAction => 'Hoàn tác';

  @override
  String get txTypeAll => 'Tất cả';

  @override
  String get txTypeExpense => 'Chi tiêu';

  @override
  String get txTypeIncome => 'Thu nhập';

  @override
  String get txTypeTransfer => 'Chuyển khoản';

  @override
  String get txTypeJarDeposit => 'Nạp hũ';

  @override
  String get txTypeJarWithdraw => 'Rút hũ';

  @override
  String get txAmountLabel => 'Số tiền (VND)';

  @override
  String get txNoteLabel => 'Ghi chú (tùy chọn)';

  @override
  String get txWalletLabel => 'Ví nguồn';

  @override
  String get txToWalletLabel => 'Ví đích';

  @override
  String get txCategoryLabel => 'Danh mục';

  @override
  String get txDateLabel => 'Ngày giao dịch';

  @override
  String get txDateToday => 'Hôm nay';

  @override
  String get txDateYesterday => 'Hôm qua';

  @override
  String get txDateOther => 'Chọn ngày...';

  @override
  String get txEditTitle => 'Sửa giao dịch';

  @override
  String get txDeleteConfirmTitle => 'Xác nhận xóa';

  @override
  String get txDeleteConfirmMessage =>
      'Bạn có chắc chắn muốn xóa giao dịch này?';

  @override
  String get saveButton => 'Lưu';

  @override
  String get historySearchHint => 'Tìm theo ghi chú, danh mục...';

  @override
  String get historyFilterCurrentCycle => 'Chu kỳ này';

  @override
  String get historyFilterAllTime => 'Tất cả thời gian';

  @override
  String get historyFilterAllCategories => 'Mọi danh mục';

  @override
  String get historyEmptyTitle => 'Chưa có giao dịch';

  @override
  String get historyEmptySearch =>
      'Không tìm thấy giao dịch nào phù hợp bộ lọc.';

  @override
  String get walletsSectionTitle => 'Ví ảo';

  @override
  String get jarsSectionTitle => 'Ống heo tiết kiệm';

  @override
  String get walletRealBalance => 'Số dư thực';

  @override
  String get walletReservedBalance => 'Giữ trong Hũ';

  @override
  String get walletAvailableBalance => 'Khả dụng';

  @override
  String get walletCheckinAction => 'Chốt số dư (Check-in)';

  @override
  String walletCheckinTitle(String wallet) {
    return 'Chốt số dư: $wallet';
  }

  @override
  String get walletCheckinLedgerLabel => 'Số dư thực trên sổ hiện tại';

  @override
  String get walletCheckinActualLabel => 'Số dư thực tế hiện có (VND)';

  @override
  String get walletCheckinMatched =>
      'Khớp sổ — chỉ ghi mốc đối soát, không tạo giao dịch.';

  @override
  String get walletCheckinFirstNotice =>
      'Lần chốt đầu tiên chỉ điều chỉnh số dư, không tạo chi tiêu ảo.';

  @override
  String get walletCheckinOptionBundled => 'Ghi nhận chi tiêu sinh hoạt gộp';

  @override
  String get walletCheckinOptionAdjust =>
      'Chỉ điều chỉnh số dư (không tính vào báo cáo)';

  @override
  String get walletCheckinOptionIncome => 'Ghi nhận thu nhập bị quên';

  @override
  String get walletCheckinSaved => 'Đã chốt số dư ví!';

  @override
  String get subscriptionsSectionTitle => 'Hóa đơn cố định & Gói dịch vụ';

  @override
  String get subscriptionsAddAction => '+ Thêm gói';

  @override
  String get subscriptionsEmpty =>
      'Chưa có khoản định kỳ nào. Thêm tiền trọ, Netflix hoặc 4G để tự động trừ ngân sách.';

  @override
  String get subscriptionsConfirmAction => 'Đã trả';

  @override
  String get subscriptionsSkipAction => 'Bỏ qua';

  @override
  String get subscriptionsAddTitle => 'Thêm khoản cố định / dịch vụ';

  @override
  String get subscriptionsNameLabel => 'Tên dịch vụ / Hóa đơn';

  @override
  String get subscriptionsDayLabel => 'Ngày thanh toán hàng tháng (1–31)';

  @override
  String get subscriptionsSaved => 'Đã thêm khoản định kỳ!';

  @override
  String jarProgressTarget(String target) {
    return 'Mục tiêu $target';
  }

  @override
  String get reportsEmptyTitle => 'Chưa có báo cáo';

  @override
  String get reportsEmptyMessage =>
      'Ghi chép giao dịch để xem phân tích chi tiêu và tỷ lệ ngân sách 50/30/20.';

  @override
  String get reportsTotalIncome => 'Tổng Thu';

  @override
  String get reportsTotalExpense => 'Tổng Chi';

  @override
  String get reportsNetCashflow => 'Dòng tiền ròng';

  @override
  String get reportsBudgetProgressTitle => 'Tiến độ ngân sách chu kỳ';

  @override
  String reportsBudgetUsedPct(int pct) {
    return 'Đã dùng $pct% ngân sách chu kỳ';
  }

  @override
  String get reportsBucketSectionTitle => 'Tỷ trọng 50 / 30 / 20 thực tế';

  @override
  String get reportsBucketSectionSubtitle =>
      'Tính từ danh mục Thiết yếu, Mong muốn và nạp Hũ trong chu kỳ';

  @override
  String get reportsBucketNeeds => 'Thiết yếu (50%)';

  @override
  String get reportsBucketNeedsDesc => 'Nhà ở, ăn uống, hóa đơn, di chuyển';

  @override
  String get reportsBucketWants => 'Mong muốn (30%)';

  @override
  String get reportsBucketWantsDesc => 'Cà phê, giải trí, mua sắm';

  @override
  String get reportsBucketSavings => 'Tiết kiệm & Hũ (20%)';

  @override
  String get reportsBucketSavingsDesc => 'Tích lũy ống heo, quỹ dự phòng';

  @override
  String get reportsCategorySectionTitle => 'Chi tiêu theo danh mục';

  @override
  String get reportsCategorySectionSubtitle =>
      'Xếp hạng danh mục chi nhiều nhất trong chu kỳ';

  @override
  String get reportsCategoryEmpty =>
      'Chưa có dữ liệu danh mục chi tiêu trong chu kỳ này.';

  @override
  String get reportsTrendTitle => 'Xu hướng Thu / Chi gần đây';

  @override
  String get reportsTrendSubtitle =>
      'So sánh dòng tiền theo từng ngày hoạt động';

  @override
  String get settingsSecurityTitle => '100% Dữ liệu lưu trên máy';

  @override
  String get settingsSecurityDesc =>
      'Mã hóa AES-256 (SQLite3MultipleCiphers). Không liên kết ngân hàng.';

  @override
  String get settingsAppearanceTitle => 'Giao diện & Ngôn ngữ';

  @override
  String get settingsAppearanceSubtitle =>
      'Tùy chỉnh chế độ sáng/tối và ngôn ngữ hiển thị';

  @override
  String get settingsThemeModeLabel => 'Chế độ giao diện';

  @override
  String get settingsThemeSystem => 'Hệ thống';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsLanguageLabel => 'Ngôn ngữ';

  @override
  String get settingsCycleSectionTitle => 'Chu kỳ & Ngân sách';

  @override
  String get settingsCycleSectionSubtitle =>
      'Điều chỉnh ngân sách tháng hoặc ngày bắt đầu chu kỳ';

  @override
  String get settingsEditCycleTitle => 'Đổi ngân sách & ngày bắt đầu chu kỳ';

  @override
  String settingsEditCycleSubtitle(int day) {
    return 'Chu kỳ hiện tại bắt đầu từ ngày $day';
  }

  @override
  String get settingsRerunOnboardingTitle => 'Đổi bộ mẫu khởi tạo (Onboarding)';

  @override
  String get settingsRerunOnboardingSubtitle =>
      'Chọn lại bộ mẫu Sinh viên, Văn phòng 50/30/20 hoặc Freelancer.';

  @override
  String get settingsBackupSectionTitle => 'Bảo mật & Sao lưu cục bộ';

  @override
  String get settingsBackupSectionSubtitle =>
      'Xuất và khôi phục bản sao lưu .pouchy trên mọi hệ điều hành';

  @override
  String get settingsLastBackupNever =>
      'Chưa sao lưu — hãy xuất file .pouchy để bảo vệ dữ liệu';

  @override
  String settingsLastBackupAt(String date) {
    return 'Sao lưu gần nhất: $date';
  }

  @override
  String get settingsExportTitle => 'Xuất sao lưu mã hóa (.pouchy)';

  @override
  String get settingsExportSubtitle =>
      'File mã hóa bằng mật khẩu, dùng được trên Android, iOS & máy tính.';

  @override
  String get settingsExportJsonTitle => 'Xuất file JSON (không mã hóa)';

  @override
  String get settingsExportJsonWarningTitle =>
      'Cảnh báo file JSON không mã hóa';

  @override
  String get settingsExportJsonWarningBody =>
      'File JSON này KHÔNG được mã hóa — bất kỳ ai có file đều đọc được dữ liệu chi tiêu. Hãy lưu trữ cẩn thận hoặc dùng file .pouchy.';

  @override
  String get settingsExportCsvTitle => 'Xuất giao dịch CSV (Excel / Sheets)';

  @override
  String get settingsImportTitle => 'Khôi phục từ sao lưu (.pouchy / .json)';

  @override
  String get settingsImportSubtitle =>
      'Chọn file sao lưu với cơ chế rollback an toàn.';

  @override
  String get settingsBackupPasswordExportTitle => 'Đặt mật khẩu sao lưu';

  @override
  String get settingsBackupPasswordImportTitle => 'Nhập mật khẩu sao lưu';

  @override
  String get settingsBackupPasswordHint => 'Mật khẩu sao lưu';

  @override
  String get settingsBackupPasswordConfirmHint => 'Nhập lại mật khẩu';

  @override
  String get settingsBackupPasswordEmpty => 'Mật khẩu không được để trống';

  @override
  String get settingsBackupPasswordMismatch => 'Mật khẩu nhập lại không khớp';

  @override
  String get settingsImportConfirmTitle => 'Khôi phục dữ liệu';

  @override
  String get settingsImportConfirmMessage =>
      'Hành động này sẽ thay thế dữ liệu hiện tại bằng dữ liệu từ file sao lưu. Bạn có muốn tiếp tục?';

  @override
  String get settingsImportConfirmAction => 'Khôi phục';

  @override
  String settingsExportSuccess(String path) {
    return 'Đã xuất sao lưu thành công:\n$path';
  }

  @override
  String settingsExportError(String error) {
    return 'Xuất sao lưu thất bại: $error';
  }

  @override
  String get settingsImportNoFile => 'Chưa chọn file sao lưu nào.';

  @override
  String get settingsImportSuccess => 'Đã khôi phục dữ liệu thành công!';

  @override
  String get settingsImportWrongPassword =>
      'Sai mật khẩu hoặc file .pouchy bị hỏng.';

  @override
  String get settingsImportInvalidFormat =>
      'File đã chọn không phải bản sao lưu Pouchy hợp lệ.';

  @override
  String get settingsImportUnsupportedVersion =>
      'Bản sao lưu này được tạo từ phiên bản Pouchy mới hơn.';

  @override
  String settingsImportError(String error) {
    return 'Khôi phục thất bại: $error';
  }

  @override
  String get settingsCycleSaved => 'Đã cập nhật chu kỳ ngân sách!';

  @override
  String get securityAppLockTitle => 'Khóa ứng dụng (PIN 6 số)';

  @override
  String get securityBiometricsTitle => 'Mở khóa sinh trắc học';

  @override
  String get securityPinSetupTitle => 'Đặt mã PIN 6 số';

  @override
  String get securityPinVerifyTitle => 'Nhập mã PIN hiện tại';

  @override
  String get securityPinHint => 'Mã PIN 6 chữ số';

  @override
  String get securityPinConfirmHint => 'Nhập lại mã PIN 6 số';

  @override
  String get securityPinInvalid => 'Mã PIN phải gồm đúng 6 chữ số';

  @override
  String get securityPinMismatch => 'Mã PIN nhập lại không khớp';

  @override
  String get securityPinWrong => 'Sai mã PIN. Vui lòng thử lại.';

  @override
  String get securityPinEnabled => 'Đã bật khóa mã PIN!';

  @override
  String get securityPinDisabled => 'Đã tắt khóa mã PIN.';

  @override
  String get securityUnlockTitle => 'Mở khóa Pouchy';

  @override
  String get securityUnlockBiometricReason =>
      'Xác thực sinh trắc học để mở Pouchy';

  @override
  String get securityUnlockBiometricButton => 'Mở bằng vân tay / FaceID';

  @override
  String get securityForgotPinButton => 'Quên mã PIN?';

  @override
  String get securityForgotPinBioReset =>
      'Xác thực sinh trắc học để đổi PIN mà không mất dữ liệu';

  @override
  String get securityForgotPinWipeTitle => 'Xóa dữ liệu cục bộ & đặt lại PIN?';

  @override
  String get securityForgotPinWipeBody =>
      'Sinh trắc học đang tắt nên đặt lại PIN sẽ xóa dữ liệu trên máy này. Bạn có thể khôi phục lại từ file sao lưu .pouchy sau đó.';

  @override
  String get securityForgotPinWipeConfirm => 'Xóa dữ liệu & Đặt lại PIN';

  @override
  String securityBackupReminderNever(int days) {
    return 'Bạn đã dùng $days ngày nhưng chưa sao lưu. Hãy xuất file .pouchy ngay để bảo vệ dữ liệu.';
  }

  @override
  String securityBackupReminderStale(int days) {
    return 'Bản sao lưu gần nhất đã quá $days ngày. Hãy xuất bản .pouchy mới.';
  }

  @override
  String get errorGenericTitle => 'Đã xảy ra lỗi';

  @override
  String get splashTagline => 'Tiết kiệm vui · Chi tiêu nhẹ nhàng';
}
