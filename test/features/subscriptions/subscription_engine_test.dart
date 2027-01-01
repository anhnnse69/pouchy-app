import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/budgets/domain/budget_period_calculator.dart';
import 'package:pouchy_app/features/onboarding/data/onboarding_repository.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';
import 'package:pouchy_app/features/subscriptions/data/subscription_repository.dart';
import 'package:pouchy_app/features/subscriptions/domain/subscription_schedule.dart';

Subscription _fakeSub({
  String billingCycle = 'monthly',
  int intervalValue = 1,
  int? billingDay = 31,
}) => Subscription(
  id: 'sub_1',
  name: 'Netflix',
  type: 'expense',
  currentAmount: 260000,
  currencyCode: 'VND',
  walletId: StarterTemplates.cashWalletId,
  billingCycle: billingCycle,
  intervalValue: intervalValue,
  billingDay: billingDay,
  remindDaysBefore: '3,1',
  executionMode: 'prompt_confirm',
  status: 'active',
  createdAt: 1,
  updatedAt: 1,
);

void main() {
  group('SubscriptionSchedule (PRD H-06)', () {
    test('generates deterministic occurrence IDs', () {
      expect(
        SubscriptionSchedule.occurrenceId('sub_1', const LocalDate(2026, 4, 5)),
        'occ_sub_1_2026-04-05',
      );
    });

    test('clamps day 31 across Feb while restoring Mar 31', () {
      final dates = SubscriptionSchedule.generateDueDates(
        subscription: _fakeSub(billingCycle: 'monthly', billingDay: 31),
        fromDate: const LocalDate(2026, 1, 1),
        upToDate: const LocalDate(2026, 4, 30),
      );
      expect(dates, const [
        LocalDate(2026, 1, 31),
        LocalDate(2026, 2, 28),
        LocalDate(2026, 3, 31),
        LocalDate(2026, 4, 30),
      ]);
    });

    test('advances to next month when fromDate is past billingDay', () {
      final dates = SubscriptionSchedule.generateDueDates(
        subscription: _fakeSub(billingCycle: 'monthly', billingDay: 5),
        fromDate: const LocalDate(2026, 4, 10),
        upToDate: const LocalDate(2026, 5, 10),
      );
      expect(dates, const [LocalDate(2026, 5, 5)]);
    });

    test('supports daily, weekly, quarterly, yearly, and empty range', () {
      expect(
        SubscriptionSchedule.generateDueDates(
          subscription: _fakeSub(),
          fromDate: const LocalDate(2026, 5, 1),
          upToDate: const LocalDate(2026, 4, 1),
        ),
        isEmpty,
      );
      expect(
        SubscriptionSchedule.generateDueDates(
          subscription: _fakeSub(billingCycle: 'daily', intervalValue: 0),
          fromDate: const LocalDate(2026, 4, 1),
          upToDate: const LocalDate(2026, 4, 3),
        ),
        const [
          LocalDate(2026, 4, 1),
          LocalDate(2026, 4, 2),
          LocalDate(2026, 4, 3),
        ],
      );
      expect(
        SubscriptionSchedule.generateDueDates(
          subscription: _fakeSub(billingCycle: 'weekly', intervalValue: 2),
          fromDate: const LocalDate(2026, 4, 1),
          upToDate: const LocalDate(2026, 4, 20),
        ),
        const [LocalDate(2026, 4, 1), LocalDate(2026, 4, 15)],
      );
      expect(
        SubscriptionSchedule.generateDueDates(
          subscription: _fakeSub(billingCycle: 'quarterly', billingDay: 15),
          fromDate: const LocalDate(2026, 1, 1),
          upToDate: const LocalDate(2026, 7, 31),
        ),
        const [
          LocalDate(2026, 1, 15),
          LocalDate(2026, 4, 15),
          LocalDate(2026, 7, 15),
        ],
      );
      expect(
        SubscriptionSchedule.generateDueDates(
          subscription: _fakeSub(billingCycle: 'yearly', billingDay: 29),
          fromDate: const LocalDate(2024, 2, 1),
          upToDate: const LocalDate(2025, 3, 1),
        ),
        const [LocalDate(2024, 2, 29), LocalDate(2025, 2, 28)],
      );
      expect(
        () => SubscriptionSchedule.generateDueDates(
          subscription: _fakeSub(billingCycle: 'invalid'),
          fromDate: const LocalDate(2026, 4, 1),
          upToDate: const LocalDate(2026, 4, 30),
        ),
        throwsArgumentError,
      );
    });

    test(
      'resolveExpectedAmount picks latest history <= dueDate with tie-break',
      () {
        final history = [
          const SubscriptionPriceHistoryData(
            id: 'h1',
            subscriptionId: 'sub_1',
            oldAmount: null,
            newAmount: 220000,
            effectiveFrom: '2026-01-01',
            note: '',
            createdAt: 100,
          ),
          const SubscriptionPriceHistoryData(
            id: 'h2',
            subscriptionId: 'sub_1',
            oldAmount: 220000,
            newAmount: 260000,
            effectiveFrom: '2026-04-01',
            note: '',
            createdAt: 200,
          ),
          const SubscriptionPriceHistoryData(
            id: 'h3',
            subscriptionId: 'sub_1',
            oldAmount: 260000,
            newAmount: 275000,
            effectiveFrom: '2026-04-01',
            note: '',
            createdAt: 300,
          ),
        ];

        expect(
          SubscriptionSchedule.resolveExpectedAmount(
            defaultAmount: 999,
            priceHistory: history,
            dueDate: const LocalDate(2025, 12, 31),
          ),
          999,
        );
        expect(
          SubscriptionSchedule.resolveExpectedAmount(
            defaultAmount: 999,
            priceHistory: history,
            dueDate: const LocalDate(2026, 3, 15),
          ),
          220000,
        );
        expect(
          SubscriptionSchedule.resolveExpectedAmount(
            defaultAmount: 999,
            priceHistory: history,
            dueDate: const LocalDate(2026, 4, 15),
          ),
          275000,
        );
      },
    );
  });

  group('SubscriptionRepository (PRD H-06)', () {
    late AppDatabase db;
    late SubscriptionRepository repo;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = SubscriptionRepository(db);
      await OnboardingRepository(db).completeOnboarding(
        template: PersonaTemplate.office,
        cycleBudget: 8000000,
        cycleStartDay: 1,
        today: const LocalDate(2026, 4, 1),
      );
    });

    tearDown(() => db.close());

    test(
      'backfills deterministically, auto-posts auto_post bills, respects price '
      'history, and aggregates cycle fixed expenses (including overdue)',
      () async {
        // Empty backfill returns 0
        expect(
          await repo.backfillOccurrences(
            today: const LocalDate(2026, 4, 15),
            upToDate: const LocalDate(2026, 4, 30),
          ),
          0,
        );

        // 1. Rent (prompt_confirm, 2,000,000/month, starts Mar 5 -> Mar overdue + Apr)
        await repo.addSubscription(
          id: 'sub_rent',
          name: 'Tiền trọ',
          type: 'expense',
          currentAmount: 2000000,
          walletId: StarterTemplates.cashWalletId,
          billingDay: 5,
          executionMode: 'prompt_confirm',
          effectiveFrom: const LocalDate(2026, 3, 5),
        );

        // 2. Electricity (auto_post, starts Apr 10, price changes May 1)
        await repo.addSubscription(
          id: 'sub_elec',
          name: 'Tiền điện',
          type: 'expense',
          currentAmount: 300000,
          walletId: StarterTemplates.cashWalletId,
          billingDay: 10,
          executionMode: 'auto_post',
          effectiveFrom: const LocalDate(2026, 4, 10),
        );
        await repo.recordPriceChange(
          historyId: 'sph_elec_may',
          subscriptionId: 'sub_elec',
          newAmount: 360000,
          effectiveFrom: const LocalDate(2026, 5, 1),
        );

        // 3. Salary (income — excluded from fixed expense burn)
        await repo.addSubscription(
          id: 'sub_salary',
          name: 'Lương',
          type: 'income',
          currentAmount: 15000000,
          walletId: StarterTemplates.cashWalletId,
          billingDay: 1,
          executionMode: 'prompt_confirm',
          effectiveFrom: const LocalDate(2026, 4, 1),
        );

        // Backfill through April 30 on April 15
        final inserted = await repo.backfillOccurrences(
          today: const LocalDate(2026, 4, 15),
          upToDate: const LocalDate(2026, 4, 30),
        );
        expect(inserted, 4); // Rent Mar+Apr, Elec Apr, Salary Apr

        // Idempotent re-run creates 0 duplicates
        expect(
          await repo.backfillOccurrences(
            today: const LocalDate(2026, 4, 15),
            upToDate: const LocalDate(2026, 4, 30),
          ),
          0,
        );

        // Streams emit active subs & pending occurrences
        expect(await repo.watchActiveSubscriptions().first, hasLength(3));
        expect(
          await repo
              .watchPendingOccurrences(const LocalDate(2026, 4, 30))
              .first,
          hasLength(3), // Rent Mar, Rent Apr, Salary Apr (Elec Apr auto-posted)
        );

        // Cycle fixed expenses for April:
        // Rent Mar (overdue pending 2M) + Rent Apr (pending 2M) + Elec Apr (posted 300k)
        final aprilRange = BudgetPeriodCalculator.forDate(
          today: const LocalDate(2026, 4, 15),
          cycleStartDay: 1,
        );
        final summary1 = await repo.getCycleFixedExpenses(aprilRange);
        expect(summary1.fullCycleFixedExpenses, 4300000);
        expect(summary1.postedFixedExpenses, 300000);

        // Skip overdue March rent -> drops 2M
        await repo.skipOccurrence('occ_sub_rent_2026-03-05');
        final summary2 = await repo.getCycleFixedExpenses(aprilRange);
        expect(summary2.fullCycleFixedExpenses, 2300000);
        expect(summary2.postedFixedExpenses, 300000);

        // Confirm April rent with actual amount 2,100,000 -> reflects actual!
        await repo.confirmOccurrence(
          occurrenceId: 'occ_sub_rent_2026-04-05',
          actualAmount: 2100000,
        );
        final summary3 = await repo.getCycleFixedExpenses(aprilRange);
        expect(summary3.fullCycleFixedExpenses, 2400000);
        expect(summary3.postedFixedExpenses, 2400000);

        // Backfill into May -> Electricity uses new 360k price!
        await repo.backfillOccurrences(
          today: const LocalDate(2026, 5, 1),
          upToDate: const LocalDate(2026, 5, 31),
        );
        final mayElec = await (db.select(
          db.subscriptionOccurrences,
        )..where((t) => t.id.equals('occ_sub_elec_2026-05-10'))).getSingle();
        expect(mayElec.expectedAmount, 360000);
      },
    );

    test(
      'validates inputs, handles missing history, and guards double confirm',
      () async {
        await expectLater(
          () => repo.addSubscription(
            id: 'bad',
            name: 'Bad',
            type: 'expense',
            currentAmount: 0,
            walletId: StarterTemplates.cashWalletId,
            effectiveFrom: const LocalDate(2026, 4, 1),
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => repo.recordPriceChange(
            historyId: 'h',
            subscriptionId: 'missing',
            newAmount: 0,
            effectiveFrom: const LocalDate(2026, 4, 1),
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => repo.recordPriceChange(
            historyId: 'h',
            subscriptionId: 'missing',
            newAmount: 100000,
            effectiveFrom: const LocalDate(2026, 4, 1),
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => repo.confirmOccurrence(occurrenceId: 'missing'),
          throwsArgumentError,
        );

        // Insert raw subscription without price history to cover createdAt fallback
        final createdMs = DateTime(
          2026,
          4,
          1,
          8,
        ).toUtc().millisecondsSinceEpoch;
        await db
            .into(db.subscriptions)
            .insert(
              SubscriptionsCompanion.insert(
                id: 'sub_no_hist',
                name: '4G',
                type: 'expense',
                currentAmount: 90000,
                walletId: StarterTemplates.cashWalletId,
                billingCycle: 'monthly',
                executionMode: 'prompt_confirm',
                createdAt: createdMs,
                updatedAt: createdMs,
              ),
            );
        expect(
          await repo.backfillOccurrences(
            today: const LocalDate(2026, 4, 10),
            upToDate: const LocalDate(2026, 4, 30),
          ),
          1,
        );

        await expectLater(
          () => repo.confirmOccurrence(
            occurrenceId: 'occ_sub_no_hist_2026-04-01',
            actualAmount: 0,
          ),
          throwsArgumentError,
        );

        await repo.confirmOccurrence(
          occurrenceId: 'occ_sub_no_hist_2026-04-01',
        );
        await expectLater(
          () => repo.confirmOccurrence(
            occurrenceId: 'occ_sub_no_hist_2026-04-01',
          ),
          throwsStateError,
        );
      },
    );
  });
}
