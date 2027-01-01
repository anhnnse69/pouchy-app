import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/onboarding/data/onboarding_repository.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';

void main() {
  late AppDatabase db;
  late OnboardingRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = OnboardingRepository(db);
  });

  tearDown(() => db.close());

  group('OnboardingRepository', () {
    test(
      'isCompleted is false before onboarding and true after atomic seed',
      () async {
        expect(await repo.isCompleted(), isFalse);

        await repo.completeOnboarding(
          template: PersonaTemplate.office,
          cycleBudget: 8000000,
          cycleStartDay: 25,
          today: const LocalDate(2026, 12, 26),
          nowEpochMs: 1000,
        );

        expect(await repo.isCompleted(), isTrue);

        final wallets = await db.select(db.wallets).get();
        final categories = await db.select(db.categories).get();
        final jars = await db.select(db.savingsJars).get();
        final presets = await db.select(db.quickPresets).get();
        final periods = await db.select(db.budgetPeriods).get();

        expect(wallets, hasLength(3));
        expect(
          categories.any((c) => c.id == StarterTemplates.bundledCategoryId),
          isTrue,
        );
        expect(jars, hasLength(1));
        expect(presets, hasLength(3));
        expect(periods.single.startDate, '2026-12-25');
        expect(periods.single.endDate, '2027-01-24');
        expect(periods.single.budgetAmount, 8000000);
      },
    );

    test('rejects negative cycleBudget', () {
      expect(
        () => repo.completeOnboarding(
          template: PersonaTemplate.student,
          cycleBudget: -500,
          cycleStartDay: 1,
          today: const LocalDate(2026, 12, 26),
        ),
        throwsArgumentError,
      );
    });

    test(
      'updateCycleSettings updates existing period, inserts new period, and validates inputs',
      () async {
        await repo.completeOnboarding(
          template: PersonaTemplate.office,
          cycleBudget: 8000000,
          cycleStartDay: 1,
          today: const LocalDate(2026, 5, 10),
        );

        // Update existing period in place
        await repo.updateCycleSettings(
          cycleBudget: 9500000,
          cycleStartDay: 1,
          today: const LocalDate(2026, 5, 10),
        );
        var periods = await db.select(db.budgetPeriods).get();
        expect(periods.single.budgetAmount, 9500000);

        // Change cycleStartDay -> creates new period for the new start date
        await repo.updateCycleSettings(
          cycleBudget: 10000000,
          cycleStartDay: 5,
          today: const LocalDate(2026, 5, 10),
        );
        periods = await db.select(db.budgetPeriods).get();
        expect(periods, hasLength(2));
        expect(
          periods.any(
            (p) => p.startDate == '2026-05-05' && p.budgetAmount == 10000000,
          ),
          isTrue,
        );

        expect(
          () => repo.updateCycleSettings(
            cycleBudget: -1,
            cycleStartDay: 1,
            today: const LocalDate(2026, 5, 10),
          ),
          throwsArgumentError,
        );
        expect(
          () => repo.updateCycleSettings(
            cycleBudget: 1000000,
            cycleStartDay: 32,
            today: const LocalDate(2026, 5, 10),
          ),
          throwsArgumentError,
        );
      },
    );
  });
}
