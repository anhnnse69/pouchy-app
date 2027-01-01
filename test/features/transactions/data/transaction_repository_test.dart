import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/budgets/domain/budget_period_calculator.dart';
import 'package:pouchy_app/features/onboarding/data/onboarding_repository.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';
import 'package:pouchy_app/features/transactions/data/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = TransactionRepository(db);
    await OnboardingRepository(db).completeOnboarding(
      template: PersonaTemplate.office,
      cycleBudget: 3000000,
      cycleStartDay: 1,
      today: const LocalDate(2026, 12, 15),
      nowEpochMs: 1000,
    );
  });

  tearDown(() => db.close());

  group('TransactionRepository', () {
    test(
      'records expense, increments category usage_count, soft-deletes & restores',
      () async {
        final nowMs = DateTime(2026, 12, 15, 10).toUtc().millisecondsSinceEpoch;

        await repo.addTransaction(
          id: 'tx1',
          type: 'expense',
          amount: 45000,
          walletId: StarterTemplates.cashWalletId,
          categoryId: StarterTemplates.foodCategoryId,
          note: 'Phở bò',
          occurredAtMs: nowMs,
          nowEpochMs: nowMs,
        );

        final cat =
            await (db.select(db.categories)
                  ..where((c) => c.id.equals(StarterTemplates.foodCategoryId)))
                .getSingle();
        expect(cat.usageCount, 1);

        expect(await repo.watchRecent().first, hasLength(1));

        await repo.softDelete('tx1');
        expect(await repo.watchRecent().first, isEmpty);

        await repo.restore('tx1');
        expect(await repo.watchRecent().first, hasLength(1));

        final updatedAt = DateTime(
          2026,
          12,
          14,
          8,
        ).toUtc().millisecondsSinceEpoch;
        await repo.updateTransaction(
          id: 'tx1',
          type: 'expense',
          amount: 55000,
          walletId: StarterTemplates.cashWalletId,
          categoryId: StarterTemplates.foodCategoryId,
          note: 'Phở đặc biệt',
          occurredAtMs: updatedAt,
        );

        final all = await repo.watchAll().first;
        expect(all, hasLength(1));
        expect(all.single.amount, 55000);
        expect(all.single.note, 'Phở đặc biệt');
        expect(all.single.occurredAt, updatedAt);
      },
    );

    test('logs expense and piggy_drop presets via logFromPreset', () async {
      final presets = await db.select(db.quickPresets).get();
      final nowMs = DateTime(2026, 12, 15, 9).toUtc().millisecondsSinceEpoch;

      await repo.logFromPreset(
        id: 'tx_preset_1',
        preset: presets.first,
        occurredAtMs: nowMs,
        nowEpochMs: nowMs,
      );

      const piggyPreset = QuickPreset(
        id: 'p_piggy',
        label: 'Thả heo 20k',
        amount: 20000,
        type: 'jar_deposit',
        walletId: StarterTemplates.cashWalletId,
        jarId: 'jar_emergency',
        countsTowardBudget: 1,
        iconKey: 'piggy',
        sortOrder: 9,
        createdAt: 1,
        updatedAt: 1,
      );
      await repo.logFromPreset(
        id: 'tx_preset_2',
        preset: piggyPreset,
        occurredAtMs: nowMs + 1,
        nowEpochMs: nowMs + 1,
      );

      final txs = await repo.watchRecent().first;
      expect(txs, hasLength(2));
      expect(txs.first.entryMode, 'piggy_drop');
      expect(txs.first.countsTowardBudget, 1);
    });

    test('validates amount, jarFundedAmount, and transfer destination', () {
      final nowMs = DateTime(2026, 12, 15).toUtc().millisecondsSinceEpoch;

      expect(
        () => repo.addTransaction(
          id: 'bad1',
          type: 'expense',
          amount: 0,
          walletId: StarterTemplates.cashWalletId,
          occurredAtMs: nowMs,
        ),
        throwsArgumentError,
      );

      expect(
        () => repo.addTransaction(
          id: 'bad2',
          type: 'expense',
          amount: 50000,
          jarFundedAmount: 60000,
          walletId: StarterTemplates.cashWalletId,
          occurredAtMs: nowMs,
        ),
        throwsArgumentError,
      );

      expect(
        () => repo.addTransaction(
          id: 'bad3',
          type: 'transfer',
          amount: 50000,
          walletId: StarterTemplates.cashWalletId,
          toWalletId: StarterTemplates.cashWalletId,
          occurredAtMs: nowMs,
        ),
        throwsArgumentError,
      );
    });

    test(
      'computes cycle spending summary with prior/today split, jar funding & piggy drops',
      () async {
        const range = BudgetCycleRange(
          startDate: LocalDate(2026, 12, 1),
          endDate: LocalDate(2026, 12, 31),
        );
        const today = LocalDate(2026, 12, 15);

        int localMs(int y, int m, int d) =>
            DateTime(y, m, d, 12).toUtc().millisecondsSinceEpoch;

        // Out-of-cycle expense (Nov 30) -> ignored
        await repo.addTransaction(
          id: 'out',
          type: 'expense',
          amount: 999000,
          walletId: StarterTemplates.cashWalletId,
          occurredAtMs: localMs(2026, 11, 30),
        );
        // Prior day expense (Dec 10): 80k
        await repo.addTransaction(
          id: 'p_exp',
          type: 'expense',
          amount: 80000,
          walletId: StarterTemplates.cashWalletId,
          occurredAtMs: localMs(2026, 12, 10),
        );
        // Prior day budget-counted piggy drop (Dec 10): 45k
        await repo.addTransaction(
          id: 'p_piggy',
          type: 'jar_deposit',
          amount: 45000,
          walletId: StarterTemplates.cashWalletId,
          jarId: 'jar_emergency',
          countsTowardBudget: true,
          occurredAtMs: localMs(2026, 12, 10),
        );
        // Today laptop expense (Dec 15): 15M with 14.9M jar-funded -> charges 100k
        await repo.addTransaction(
          id: 't_exp',
          type: 'expense',
          amount: 15000000,
          jarFundedAmount: 14900000,
          walletId: StarterTemplates.cashWalletId,
          occurredAtMs: localMs(2026, 12, 15),
        );
        // Today budget-counted piggy drop (Dec 15): 20k
        await repo.addTransaction(
          id: 't_piggy',
          type: 'jar_deposit',
          amount: 20000,
          walletId: StarterTemplates.cashWalletId,
          jarId: 'jar_emergency',
          countsTowardBudget: true,
          occurredAtMs: localMs(2026, 12, 15),
        );
        // Today planned salary-to-jar transfer (countsTowardBudget = false) -> ignored
        await repo.addTransaction(
          id: 't_planned_jar',
          type: 'jar_deposit',
          amount: 500000,
          walletId: StarterTemplates.cashWalletId,
          jarId: 'jar_emergency',
          countsTowardBudget: false,
          occurredAtMs: localMs(2026, 12, 15),
        );

        final summary = await repo.getCycleSpendingSummary(
          cycleRange: range,
          today: today,
        );
        expect(summary.priorDaysDailyExpenses, 80000);
        expect(summary.priorDaysPiggyDrops, 45000);
        expect(summary.todayDailyExpenses, 100000);
        expect(summary.todayPiggyDrops, 20000);
      },
    );
  });
}
