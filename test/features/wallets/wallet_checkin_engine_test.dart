import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/onboarding/data/onboarding_repository.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';
import 'package:pouchy_app/features/wallets/data/wallet_checkin_repository.dart';
import 'package:pouchy_app/features/wallets/domain/wallet_checkin_plan.dart';

void main() {
  group('WalletCheckinPlanner (PRD H-05)', () {
    const today = LocalDate(2026, 4, 20);

    test('diff == 0 recommends none with empty slices', () {
      final plan = WalletCheckinPlanner.plan(
        ledgerRealBalance: 500000,
        reportedBalance: 500000,
        today: today,
        lastCheckpointDate: const LocalDate(2026, 4, 19),
      );
      expect(plan.diff, 0);
      expect(plan.recommendedResolution, CheckinResolution.none);
      expect(plan.bundleSlices, isEmpty);
    });

    test('first check-in always recommends adjustOnly (no fake expenses)', () {
      final plan = WalletCheckinPlanner.plan(
        ledgerRealBalance: 1000000,
        reportedBalance: 850000,
        today: today,
      );
      expect(plan.isFirstCheckin, isTrue);
      expect(plan.diff, 150000);
      expect(plan.recommendedResolution, CheckinResolution.adjustOnly);
    });

    test('negative diff flags needsNegativeDiffChoice', () {
      final plan = WalletCheckinPlanner.plan(
        ledgerRealBalance: 500000,
        reportedBalance: 700000,
        today: today,
        lastCheckpointDate: const LocalDate(2026, 4, 18),
      );
      expect(plan.diff, -200000);
      expect(plan.needsNegativeDiffChoice, isTrue);
      expect(plan.recommendedResolution, CheckinResolution.adjustOnly);
    });

    test(
      'positive diff across 2-7 days splits evenly with remainder on today',
      () {
        final plan = WalletCheckinPlanner.plan(
          ledgerRealBalance: 1000000,
          reportedBalance: 900000,
          today: today,
          lastCheckpointDate: const LocalDate(2026, 4, 17), // 3 days gap
          dailyLimit: 40000,
        );
        expect(plan.diff, 100000);
        expect(plan.daysSinceLastCheckin, 3);
        expect(plan.isUnusuallyLarge, isTrue); // 100k > 2 * 40k
        expect(plan.isLongGap, isFalse);
        expect(plan.recommendedResolution, CheckinResolution.bundledExpense);
        expect(plan.bundleSlices, hasLength(3));
        expect(plan.bundleSlices[0].date, const LocalDate(2026, 4, 18));
        expect(plan.bundleSlices[0].amount, 33333);
        expect(plan.bundleSlices[1].date, const LocalDate(2026, 4, 19));
        expect(plan.bundleSlices[1].amount, 33333);
        expect(plan.bundleSlices[2].date, const LocalDate(2026, 4, 20));
        expect(plan.bundleSlices[2].amount, 33334);
      },
    );

    test('gap > 7 days flags isLongGap and recommends adjustOnly', () {
      final plan = WalletCheckinPlanner.plan(
        ledgerRealBalance: 1000000,
        reportedBalance: 600000,
        today: today,
        lastCheckpointDate: const LocalDate(2026, 4, 1), // 19 days gap
      );
      expect(plan.isLongGap, isTrue);
      expect(plan.recommendedResolution, CheckinResolution.adjustOnly);
      expect(plan.bundleSlices, hasLength(1));
      expect(plan.bundleSlices.single.amount, 400000);
    });

    test('splitBundleAcrossDays handles non-positive totalAmount', () {
      expect(
        WalletCheckinPlanner.splitBundleAcrossDays(
          totalAmount: 0,
          today: today,
          daysGap: 3,
        ),
        isEmpty,
      );
    });
  });

  group('WalletCheckinRepository (PRD H-05)', () {
    late AppDatabase db;
    late WalletCheckinRepository repo;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = WalletCheckinRepository(db);
      await OnboardingRepository(db).completeOnboarding(
        template: PersonaTemplate.office,
        cycleBudget: 8000000,
        cycleStartDay: 1,
        today: const LocalDate(2026, 4, 1),
      );
      // Seed 1,000,000 initial balance on Cash wallet
      await (db.update(db.wallets)
            ..where((t) => t.id.equals(StarterTemplates.cashWalletId)))
          .write(const WalletsCompanion(initialBalance: Value(1000000)));
    });

    tearDown(() => db.close());

    test('getContext throws on unknown wallet', () async {
      await expectLater(
        () => repo.getContext('missing_wallet'),
        throwsArgumentError,
      );
    });

    test(
      'first check-in adjusts balance, subsequent 3-day bundled check-in splits '
      'into 3 transactions and matches reported realBalance',
      () async {
        // 1. First check-in: ledger 1,000,000 -> reported 950,000 (adjust_out 50k)
        final ctx1 = await repo.getContext(StarterTemplates.cashWalletId);
        expect(ctx1.isFirstCheckin, isTrue);
        expect(ctx1.ledgerRealBalance, 1000000);

        const day1 = LocalDate(2026, 4, 10);
        final plan1 = WalletCheckinPlanner.plan(
          ledgerRealBalance: ctx1.ledgerRealBalance,
          reportedBalance: 950000,
          today: day1,
        );
        final res1 = await repo.applyCheckin(
          checkpointId: 'chk_1',
          walletId: StarterTemplates.cashWalletId,
          plan: plan1,
          resolution: CheckinResolution.adjustOnly,
          today: day1,
          nowEpochMs: DateTime(2026, 4, 10, 20).toUtc().millisecondsSinceEpoch,
        );
        expect(res1.createdTransactionIds, hasLength(1));

        // 2. Second check-in 3 days later: ledger 950,000 -> reported 850,000
        final ctx2 = await repo.getContext(StarterTemplates.cashWalletId);
        expect(ctx2.isFirstCheckin, isFalse);
        expect(ctx2.ledgerRealBalance, 950000);

        const day2 = LocalDate(2026, 4, 13);
        final plan2 = WalletCheckinPlanner.plan(
          ledgerRealBalance: ctx2.ledgerRealBalance,
          reportedBalance: 850000,
          today: day2,
          lastCheckpointDate: ctx2.lastCheckpointDate,
        );
        final res2 = await repo.applyCheckin(
          checkpointId: 'chk_2',
          walletId: StarterTemplates.cashWalletId,
          plan: plan2,
          resolution: CheckinResolution.bundledExpense,
          today: day2,
          nowEpochMs: DateTime(2026, 4, 13, 20).toUtc().millisecondsSinceEpoch,
        );
        expect(res2.createdTransactionIds, hasLength(3));

        // Real balance must now equal reported 850,000
        final ctxAfter = await repo.getContext(StarterTemplates.cashWalletId);
        expect(ctxAfter.ledgerRealBalance, 850000);

        // 3. Backdated expense reduces bundle, then soft-deletes when <= 0
        final bundleId = res2.createdTransactionIds.last; // 33,334
        expect(
          await repo.reduceBundleForBackdatedExpense(
            bundleTransactionId: bundleId,
            expenseAmount: 10000,
          ),
          isTrue,
        );
        final reduced = await (db.select(
          db.transactions,
        )..where((t) => t.id.equals(bundleId))).getSingle();
        expect(reduced.amount, 23334);

        expect(
          await repo.reduceBundleForBackdatedExpense(
            bundleTransactionId: bundleId,
            expenseAmount: 25000,
          ),
          isTrue,
        );
        final deleted = await (db.select(
          db.transactions,
        )..where((t) => t.id.equals(bundleId))).getSingle();
        expect(deleted.deletedAt, isNotNull);

        expect(
          await repo.reduceBundleForBackdatedExpense(
            bundleTransactionId: bundleId,
            expenseAmount: 5000,
          ),
          isFalse,
        );
        await expectLater(
          () => repo.reduceBundleForBackdatedExpense(
            bundleTransactionId: bundleId,
            expenseAmount: 0,
          ),
          throwsArgumentError,
        );
      },
    );

    test('supports none, adjust_in, forgottenIncome, empty-slice fallback, and '
        'guards invalid resolution combos', () async {
      const today = LocalDate(2026, 4, 20);

      // diff == 0 -> no tx
      final noneRes = await repo.applyCheckin(
        checkpointId: 'chk_zero',
        walletId: StarterTemplates.cashWalletId,
        plan: WalletCheckinPlanner.plan(
          ledgerRealBalance: 1000000,
          reportedBalance: 1000000,
          today: today,
        ),
        resolution: CheckinResolution.none,
        today: today,
      );
      expect(noneRes.createdTransactionIds, isEmpty);

      // negative diff -> forgottenIncome
      final incPlan = WalletCheckinPlanner.plan(
        ledgerRealBalance: 1000000,
        reportedBalance: 1200000,
        today: today,
        lastCheckpointDate: const LocalDate(2026, 4, 19),
      );
      final incRes = await repo.applyCheckin(
        checkpointId: 'chk_inc',
        walletId: StarterTemplates.cashWalletId,
        plan: incPlan,
        resolution: CheckinResolution.forgottenIncome,
        today: today,
      );
      expect(incRes.createdTransactionIds, hasLength(1));
      expect(
        (await repo.getContext(
          StarterTemplates.cashWalletId,
        )).ledgerRealBalance,
        1200000,
      );

      // negative diff -> adjust_in
      final adjInPlan = WalletCheckinPlanner.plan(
        ledgerRealBalance: 1200000,
        reportedBalance: 1250000,
        today: today,
        lastCheckpointDate: const LocalDate(2026, 4, 19),
      );
      await repo.applyCheckin(
        checkpointId: 'chk_adj_in',
        walletId: StarterTemplates.cashWalletId,
        plan: adjInPlan,
        resolution: CheckinResolution.adjustOnly,
        today: today,
      );
      expect(
        (await repo.getContext(
          StarterTemplates.cashWalletId,
        )).ledgerRealBalance,
        1250000,
      );

      // bundledExpense with empty slices falls back to single slice
      const emptySlicePlan = WalletCheckinPlan(
        ledgerRealBalance: 1250000,
        reportedBalance: 1200000,
        diff: 50000,
        isFirstCheckin: false,
        daysSinceLastCheckin: 1,
        recommendedResolution: CheckinResolution.bundledExpense,
        isUnusuallyLarge: false,
        isLongGap: false,
        needsNegativeDiffChoice: false,
        bundleSlices: [],
      );
      final singleRes = await repo.applyCheckin(
        checkpointId: 'chk_single',
        walletId: StarterTemplates.cashWalletId,
        plan: emptySlicePlan,
        resolution: CheckinResolution.bundledExpense,
        today: today,
      );
      expect(singleRes.createdTransactionIds, hasLength(1));

      // Guard: forgottenIncome with positive diff throws
      await expectLater(
        () => repo.applyCheckin(
          checkpointId: 'chk_bad1',
          walletId: StarterTemplates.cashWalletId,
          plan: emptySlicePlan,
          resolution: CheckinResolution.forgottenIncome,
          today: today,
        ),
        throwsArgumentError,
      );

      // Guard: bundledExpense with negative diff throws
      await expectLater(
        () => repo.applyCheckin(
          checkpointId: 'chk_bad2',
          walletId: StarterTemplates.cashWalletId,
          plan: incPlan,
          resolution: CheckinResolution.bundledExpense,
          today: today,
        ),
        throwsArgumentError,
      );
    });
  });
}
