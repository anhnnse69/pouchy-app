import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../budgets/domain/budget_period_calculator.dart';
import '../domain/starter_template.dart';

/// Persists account-free onboarding selections atomically (PRD Section 2, H-07).
final class OnboardingRepository {
  const OnboardingRepository(this._db);

  final AppDatabase _db;

  static const keyCompleted = 'onboarding_completed';
  static const keyCycleStartDay = 'cycle_start_day';
  static const keySelectedTemplate = 'selected_template';
  static const keyShowWeeklyEquivalent = 'show_weekly_equivalent';

  /// Returns `true` once onboarding has been completed.
  Future<bool> isCompleted() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.key.equals(keyCompleted))).getSingleOrNull();
    return row?.value == '1';
  }

  /// Seeds starter wallets, categories, 1 jar, 3 quick presets, the initial
  /// [BudgetPeriods] row, and settings inside a single DB transaction.
  Future<void> completeOnboarding({
    required PersonaTemplate template,
    required int cycleBudget,
    required int cycleStartDay,
    required LocalDate today,
    int? nowEpochMs,
  }) async {
    if (cycleBudget < 0) {
      throw ArgumentError.value(cycleBudget, 'cycleBudget', 'Must be >= 0');
    }

    final bundle = StarterTemplates.forPersona(template);
    final cycleRange = BudgetPeriodCalculator.forDate(
      today: today,
      cycleStartDay: cycleStartDay,
    );
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;

    await _db.transaction(() async {
      for (var i = 0; i < bundle.wallets.length; i++) {
        final w = bundle.wallets[i];
        await _db
            .into(_db.wallets)
            .insertOnConflictUpdate(
              WalletsCompanion.insert(
                id: w.id,
                name: w.name,
                type: w.type,
                iconKey: w.iconKey,
                colorHex: w.colorHex,
                sortOrder: Value(i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      for (var i = 0; i < bundle.categories.length; i++) {
        final c = bundle.categories[i];
        await _db
            .into(_db.categories)
            .insertOnConflictUpdate(
              CategoriesCompanion.insert(
                id: c.id,
                name: c.name,
                type: c.type,
                iconKey: c.iconKey,
                colorHex: c.colorHex,
                groupTag: Value(c.groupTag),
                isSystem: Value(c.isSystem ? 1 : 0),
                sortOrder: Value(i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      final jar = bundle.defaultJar;
      await _db
          .into(_db.savingsJars)
          .insertOnConflictUpdate(
            SavingsJarsCompanion.insert(
              id: jar.id,
              name: jar.name,
              targetAmount: jar.targetAmount,
              iconKey: jar.iconKey,
              colorHex: jar.colorHex,
              createdAt: now,
              updatedAt: now,
            ),
          );

      for (var i = 0; i < bundle.presets.length; i++) {
        final p = bundle.presets[i];
        await _db
            .into(_db.quickPresets)
            .insertOnConflictUpdate(
              QuickPresetsCompanion.insert(
                id: p.id,
                label: p.label,
                amount: p.amount,
                type: 'expense',
                walletId: StarterTemplates.cashWalletId,
                categoryId: Value(p.categoryId),
                iconKey: p.iconKey,
                sortOrder: Value(i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }

      await _db
          .into(_db.budgetPeriods)
          .insertOnConflictUpdate(
            BudgetPeriodsCompanion.insert(
              id: 'bp_${cycleRange.startDate.toIsoString()}',
              startDate: cycleRange.startDate.toIsoString(),
              endDate: cycleRange.endDate.toIsoString(),
              budgetAmount: cycleBudget,
              createdAt: now,
              updatedAt: now,
            ),
          );

      final settings = {
        keyCycleStartDay: cycleStartDay.toString(),
        keySelectedTemplate: template.name,
        keyShowWeeklyEquivalent: bundle.showWeeklyEquivalent ? '1' : '0',
        keyCompleted: '1',
      };

      for (final entry in settings.entries) {
        await _db
            .into(_db.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion.insert(
                key: entry.key,
                value: entry.value,
                updatedAt: now,
              ),
            );
      }
    });
  }

  /// Updates the active cycle start day and current cycle budget without
  /// touching existing wallets, categories, jars, or transactions.
  Future<void> updateCycleSettings({
    required int cycleBudget,
    required int cycleStartDay,
    required LocalDate today,
    int? nowEpochMs,
  }) async {
    if (cycleBudget < 0) {
      throw ArgumentError.value(cycleBudget, 'cycleBudget', 'Must be >= 0');
    }
    if (cycleStartDay < 1 || cycleStartDay > 31) {
      throw ArgumentError.value(
        cycleStartDay,
        'cycleStartDay',
        'Must be between 1 and 31',
      );
    }

    final cycleRange = BudgetPeriodCalculator.forDate(
      today: today,
      cycleStartDay: cycleStartDay,
    );
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;

    await _db.transaction(() async {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(
              key: keyCycleStartDay,
              value: cycleStartDay.toString(),
              updatedAt: now,
            ),
          );

      final existing =
          await (_db.select(_db.budgetPeriods)..where(
                (t) =>
                    t.startDate.equals(cycleRange.startDate.toIsoString()) &
                    t.deletedAt.isNull(),
              ))
              .getSingleOrNull();

      if (existing != null) {
        await (_db.update(
          _db.budgetPeriods,
        )..where((t) => t.id.equals(existing.id))).write(
          BudgetPeriodsCompanion(
            endDate: Value(cycleRange.endDate.toIsoString()),
            budgetAmount: Value(cycleBudget),
            updatedAt: Value(now),
          ),
        );
      } else {
        await _db
            .into(_db.budgetPeriods)
            .insert(
              BudgetPeriodsCompanion.insert(
                id: 'bp_${cycleRange.startDate.toIsoString()}',
                startDate: cycleRange.startDate.toIsoString(),
                endDate: cycleRange.endDate.toIsoString(),
                budgetAmount: cycleBudget,
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    });
  }
}
