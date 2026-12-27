import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/features/dashboard/domain/daily_safe_to_spend.dart';

void main() {
  group('DailySafeToSpendCalculator — PRD Appendix A (T1–T10)', () {
    test('T1: spending today subtracts directly from today limit', () {
      final result = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3000000,
          remainingDays: 30,
          todayDailyExpenses: 80000,
        ),
      );
      expect(result.dailyLimit, 100000);
      expect(result.safeToSpendToday, 20000);
      expect(result.status, BudgetHealthStatus.normal);
      expect(result.overspendAmount, 0);
    });

    test('T2: next day after T1 redistributes remaining pool', () {
      final result = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3000000,
          remainingDays: 29,
          priorDaysDailyExpenses: 80000,
        ),
      );
      expect(result.dailyLimit, 100689);
      expect(result.safeToSpendToday, 100689);
      expect(result.status, BudgetHealthStatus.normal);
    });

    test('T3a: sweeping all leftover into piggy bank brings today to 0', () {
      final result = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3000000,
          remainingDays: 30,
          todayDailyExpenses: 55000,
          todayPiggyDrops: 45000,
        ),
      );
      expect(result.dailyLimit, 100000);
      expect(result.safeToSpendToday, 0);
      expect(result.status, BudgetHealthStatus.normal);
    });

    test(
      'T3b: next day after T3a keeps limit at 100,000 (not redistributed)',
      () {
        final result = DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(
            cycleBudget: 3000000,
            remainingDays: 29,
            priorDaysDailyExpenses: 55000,
            priorDaysPiggyDrops: 45000,
          ),
        );
        expect(result.dailyLimit, 100000);
        expect(result.safeToSpendToday, 100000);
      },
    );

    test('T4: fixed rent reserved identically before and after payment', () {
      final beforePaid = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 5000000,
          remainingDays: 30,
          fullCycleFixedExpenses: 2000000,
        ),
      );
      final afterPaid = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 5000000,
          remainingDays: 30,
          fullCycleFixedExpenses: 2000000,
          postedFixedExpenses: 2000000,
        ),
      );
      expect(beforePaid.dailyLimit, 100000);
      expect(afterPaid.dailyLimit, 100000);
    });

    test('T5a & T5b: expected vs higher actual electricity bill', () {
      final expected = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3300000,
          remainingDays: 30,
          fullCycleFixedExpenses: 300000,
        ),
      );
      final actual = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3300000,
          remainingDays: 30,
          fullCycleFixedExpenses: 360000,
          postedFixedExpenses: 360000,
        ),
      );
      expect(expected.dailyLimit, 100000);
      expect(actual.dailyLimit, 98000);
      expect(actual.safeToSpendToday, 98000);
    });

    test(
      'T6a & T6b: overspending today flags overToday and absorbs tomorrow',
      () {
        final today = DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(
            cycleBudget: 3000000,
            remainingDays: 30,
            todayDailyExpenses: 130000,
          ),
        );
        expect(today.dailyLimit, 100000);
        expect(today.safeToSpendToday, -30000);
        expect(today.status, BudgetHealthStatus.overToday);
        expect(today.overspendAmount, 30000);

        final tomorrow = DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(
            cycleBudget: 3000000,
            remainingDays: 29,
            priorDaysDailyExpenses: 130000,
          ),
        );
        expect(tomorrow.dailyLimit, 98965);
        expect(tomorrow.safeToSpendToday, 98965);
        expect(tomorrow.status, BudgetHealthStatus.normal);
      },
    );

    test(
      'T7 & T8: jar-funded laptop purchase only charges unfunded portion',
      () {
        // T7: 15,000,000 - 15,000,000 jar_funded_amount = 0 charged to budget
        final fullJar = DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(
            cycleBudget: 3000000,
            remainingDays: 30,
            todayDailyExpenses: 0,
          ),
        );
        expect(fullJar.safeToSpendToday, 100000);

        // T8: 15,000,000 - 14,900,000 jar_funded_amount = 100,000 charged
        final partialJar = DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(
            cycleBudget: 3000000,
            remainingDays: 30,
            todayDailyExpenses: 100000,
          ),
        );
        expect(partialJar.dailyLimit, 100000);
        expect(partialJar.safeToSpendToday, 0);
        expect(partialJar.status, BudgetHealthStatus.normal);
      },
    );

    test(
      'T9: unpaid fixed bills exceeding cycle budget flags projectedOverCycle',
      () {
        final result = DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(
            cycleBudget: 1000000,
            remainingDays: 30,
            fullCycleFixedExpenses: 1200000,
          ),
        );
        expect(result.dailyLimit, 0);
        expect(result.safeToSpendToday, 0);
        expect(result.status, BudgetHealthStatus.projectedOverCycle);
        expect(result.overspendAmount, 200000);
      },
    );

    test('T10: final day of cycle allocates full remaining budget', () {
      final result = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3000000,
          remainingDays: 1,
          priorDaysDailyExpenses: 2900000,
        ),
      );
      expect(result.dailyLimit, 100000);
      expect(result.safeToSpendToday, 100000);
    });

    test('actual cycle overspend flags overCycle', () {
      final result = DailySafeToSpendCalculator.calculate(
        const DailySafeToSpendInput(
          cycleBudget: 3000000,
          remainingDays: 5,
          priorDaysDailyExpenses: 3150000,
        ),
      );
      expect(result.dailyLimit, 0);
      expect(result.status, BudgetHealthStatus.overCycle);
      expect(result.overspendAmount, 150000);
    });

    test('rejects remainingDays < 1', () {
      expect(
        () => DailySafeToSpendCalculator.calculate(
          const DailySafeToSpendInput(cycleBudget: 1000000, remainingDays: 0),
        ),
        throwsArgumentError,
      );
    });
  });
}
