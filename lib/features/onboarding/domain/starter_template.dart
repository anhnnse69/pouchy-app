/// Starter personas offered during account-free onboarding (PRD Section 2).
enum PersonaTemplate { student, office, freelancer }

/// 50/30/20 allocation derived from integer monthly income (Office template).
final class BudgetSplit503020 {
  const BudgetSplit503020({
    required this.needs,
    required this.wants,
    required this.savings,
  });

  final int needs;
  final int wants;
  final int savings;

  /// Cycle spending budget excludes the 20% planned savings bucket.
  int get spendingBudget => needs + wants;

  /// Splits [monthlyIncome] into 50% Needs / 30% Wants / 20% Savings using
  /// integer math so `needs + wants + savings == monthlyIncome`.
  factory BudgetSplit503020.fromIncome(int monthlyIncome) {
    if (monthlyIncome < 0) {
      throw ArgumentError.value(monthlyIncome, 'monthlyIncome', 'Must be >= 0');
    }
    final needs = (monthlyIncome * 50) ~/ 100;
    final wants = (monthlyIncome * 30) ~/ 100;
    final savings = monthlyIncome - needs - wants;
    return BudgetSplit503020(needs: needs, wants: wants, savings: savings);
  }
}

final class SeedWalletSpec {
  const SeedWalletSpec({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorHex,
  });

  final String id;
  final String name;
  final String type;
  final String iconKey;
  final String colorHex;
}

final class SeedCategorySpec {
  const SeedCategorySpec({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorHex,
    required this.groupTag,
    this.isSystem = false,
  });

  final String id;
  final String name;
  final String type;
  final String iconKey;
  final String colorHex;
  final String groupTag;
  final bool isSystem;
}

final class SeedJarSpec {
  const SeedJarSpec({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.iconKey,
    required this.colorHex,
  });

  final String id;
  final String name;
  final int targetAmount;
  final String iconKey;
  final String colorHex;
}

final class SeedPresetSpec {
  const SeedPresetSpec({
    required this.id,
    required this.label,
    required this.amount,
    required this.categoryId,
    required this.iconKey,
  });

  final String id;
  final String label;
  final int amount;
  final String categoryId;
  final String iconKey;
}

final class TemplateSeedBundle {
  const TemplateSeedBundle({
    required this.wallets,
    required this.categories,
    required this.defaultJar,
    required this.presets,
    required this.showWeeklyEquivalent,
  });

  final List<SeedWalletSpec> wallets;
  final List<SeedCategorySpec> categories;
  final SeedJarSpec defaultJar;
  final List<SeedPresetSpec> presets;
  final bool showWeeklyEquivalent;
}

/// Builds deterministic initial seed data for each [PersonaTemplate].
///
/// Every template includes the system `"Sinh hoạt (gộp)"` category required by
/// Wallet Balance Check-in (PRD H-05) and 3 default 1-tap presets.
abstract final class StarterTemplates {
  static const bundledCategoryId = 'cat_daily_bundled';
  static const foodCategoryId = 'cat_food';
  static const transportCategoryId = 'cat_transport';
  static const coffeeCategoryId = 'cat_coffee';
  static const cashWalletId = 'wallet_cash';

  static TemplateSeedBundle forPersona(PersonaTemplate template) {
    const sharedPresets = [
      SeedPresetSpec(
        id: 'preset_coffee',
        label: 'Cà phê',
        amount: 30000,
        categoryId: coffeeCategoryId,
        iconKey: 'coffee',
      ),
      SeedPresetSpec(
        id: 'preset_parking',
        label: 'Gửi xe',
        amount: 5000,
        categoryId: transportCategoryId,
        iconKey: 'parking',
      ),
      SeedPresetSpec(
        id: 'preset_lunch',
        label: 'Cơm trưa',
        amount: 40000,
        categoryId: foodCategoryId,
        iconKey: 'food',
      ),
    ];

    const bundledCategory = SeedCategorySpec(
      id: bundledCategoryId,
      name: 'Sinh hoạt (gộp)',
      type: 'expense',
      iconKey: 'bundle',
      colorHex: '#5C747D',
      groupTag: 'essential',
      isSystem: true,
    );

    return switch (template) {
      PersonaTemplate.student => const TemplateSeedBundle(
        showWeeklyEquivalent: true,
        wallets: [
          SeedWalletSpec(
            id: cashWalletId,
            name: 'Tiền mặt',
            type: 'cash',
            iconKey: 'cash',
            colorHex: '#7EE5B5',
          ),
          SeedWalletSpec(
            id: 'wallet_bank',
            name: 'Tài khoản chính',
            type: 'bank',
            iconKey: 'bank',
            colorHex: '#124B5B',
          ),
        ],
        categories: [
          SeedCategorySpec(
            id: foodCategoryId,
            name: 'Ăn uống',
            type: 'expense',
            iconKey: 'food',
            colorHex: '#EF5A5A',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: 'cat_rent',
            name: 'Tiền trọ',
            type: 'expense',
            iconKey: 'home',
            colorHex: '#124B5B',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: transportCategoryId,
            name: 'Di chuyển',
            type: 'expense',
            iconKey: 'transport',
            colorHex: '#F59E0B',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: 'cat_study',
            name: 'Học tập',
            type: 'expense',
            iconKey: 'school',
            colorHex: '#63C76A',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: coffeeCategoryId,
            name: 'Cà phê & Giải trí',
            type: 'expense',
            iconKey: 'coffee',
            colorHex: '#F7C948',
            groupTag: 'want',
          ),
          SeedCategorySpec(
            id: 'cat_allowance',
            name: 'Trợ cấp / Làm thêm',
            type: 'income',
            iconKey: 'income',
            colorHex: '#63C76A',
            groupTag: 'other',
          ),
          bundledCategory,
        ],
        defaultJar: SeedJarSpec(
          id: 'jar_emergency',
          name: 'Quỹ dự phòng',
          targetAmount: 2000000,
          iconKey: 'piggy',
          colorHex: '#7EE5B5',
        ),
        presets: sharedPresets,
      ),
      PersonaTemplate.office => const TemplateSeedBundle(
        showWeeklyEquivalent: false,
        wallets: [
          SeedWalletSpec(
            id: cashWalletId,
            name: 'Tiền mặt',
            type: 'cash',
            iconKey: 'cash',
            colorHex: '#7EE5B5',
          ),
          SeedWalletSpec(
            id: 'wallet_salary',
            name: 'Tài khoản lương',
            type: 'bank',
            iconKey: 'bank',
            colorHex: '#124B5B',
          ),
          SeedWalletSpec(
            id: 'wallet_ewallet',
            name: 'Ví điện tử',
            type: 'ewallet',
            iconKey: 'ewallet',
            colorHex: '#F7C948',
          ),
        ],
        categories: [
          SeedCategorySpec(
            id: foodCategoryId,
            name: 'Ăn uống',
            type: 'expense',
            iconKey: 'food',
            colorHex: '#EF5A5A',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: 'cat_bills',
            name: 'Nhà ở & Hóa đơn',
            type: 'expense',
            iconKey: 'home',
            colorHex: '#124B5B',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: transportCategoryId,
            name: 'Di chuyển',
            type: 'expense',
            iconKey: 'transport',
            colorHex: '#F59E0B',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: coffeeCategoryId,
            name: 'Cà phê & Mong muốn',
            type: 'expense',
            iconKey: 'coffee',
            colorHex: '#F7C948',
            groupTag: 'want',
          ),
          SeedCategorySpec(
            id: 'cat_salary',
            name: 'Lương & Thưởng',
            type: 'income',
            iconKey: 'income',
            colorHex: '#63C76A',
            groupTag: 'other',
          ),
          bundledCategory,
        ],
        defaultJar: SeedJarSpec(
          id: 'jar_emergency',
          name: 'Quỹ khẩn cấp',
          targetAmount: 20000000,
          iconKey: 'piggy',
          colorHex: '#7EE5B5',
        ),
        presets: sharedPresets,
      ),
      PersonaTemplate.freelancer => const TemplateSeedBundle(
        showWeeklyEquivalent: false,
        wallets: [
          SeedWalletSpec(
            id: cashWalletId,
            name: 'Tiền mặt',
            type: 'cash',
            iconKey: 'cash',
            colorHex: '#7EE5B5',
          ),
          SeedWalletSpec(
            id: 'wallet_business',
            name: 'Tài khoản giao dịch',
            type: 'bank',
            iconKey: 'bank',
            colorHex: '#124B5B',
          ),
          SeedWalletSpec(
            id: 'wallet_reserve',
            name: 'Quỹ dự phòng',
            type: 'bank',
            iconKey: 'shield',
            colorHex: '#63C76A',
          ),
        ],
        categories: [
          SeedCategorySpec(
            id: foodCategoryId,
            name: 'Ăn uống',
            type: 'expense',
            iconKey: 'food',
            colorHex: '#EF5A5A',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: 'cat_tools',
            name: 'Công cụ & Phần mềm',
            type: 'expense',
            iconKey: 'tools',
            colorHex: '#124B5B',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: transportCategoryId,
            name: 'Di chuyển',
            type: 'expense',
            iconKey: 'transport',
            colorHex: '#F59E0B',
            groupTag: 'essential',
          ),
          SeedCategorySpec(
            id: coffeeCategoryId,
            name: 'Cà phê & Tiếp khách',
            type: 'expense',
            iconKey: 'coffee',
            colorHex: '#F7C948',
            groupTag: 'want',
          ),
          SeedCategorySpec(
            id: 'cat_project_income',
            name: 'Thu nhập dự án',
            type: 'income',
            iconKey: 'income',
            colorHex: '#63C76A',
            groupTag: 'other',
          ),
          bundledCategory,
        ],
        defaultJar: SeedJarSpec(
          id: 'jar_reserve',
          name: 'Quỹ dự phòng',
          targetAmount: 10000000,
          iconKey: 'piggy',
          colorHex: '#7EE5B5',
        ),
        presets: sharedPresets,
      ),
    };
  }
}
