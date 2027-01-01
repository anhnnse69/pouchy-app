import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/budgets/domain/budget_period_calculator.dart';

void main() {
  group('BudgetPeriodCalculator (PRD H-07)', () {
    test('computes standard calendar month when cycleStartDay is 1', () {
      final range = BudgetPeriodCalculator.forDate(
        today: const LocalDate(2026, 12, 15),
        cycleStartDay: 1,
      );
      expect(
        range,
        const BudgetCycleRange(
          startDate: LocalDate(2026, 12, 1),
          endDate: LocalDate(2026, 12, 31),
        ),
      );
      expect(range.hashCode, range.hashCode);
      expect(range.remainingDaysFrom(const LocalDate(2026, 12, 15)), 17);
      // Clamps to >= 1 if called after endDate
      expect(range.remainingDaysFrom(const LocalDate(2027, 1, 5)), 1);
    });

    test(
      'computes payday cycle 25th across year boundary (Dec 26 -> 30 days)',
      () {
        final range = BudgetPeriodCalculator.forDate(
          today: const LocalDate(2026, 12, 26),
          cycleStartDay: 25,
        );
        expect(range.startDate, const LocalDate(2026, 12, 25));
        expect(range.endDate, const LocalDate(2027, 1, 24));
        expect(range.remainingDaysFrom(const LocalDate(2026, 12, 26)), 30);
      },
    );

    test('resolves prior month start when today is before cycleStartDay', () {
      final range = BudgetPeriodCalculator.forDate(
        today: const LocalDate(2027, 1, 10),
        cycleStartDay: 25,
      );
      expect(range.startDate, const LocalDate(2026, 12, 25));
      expect(range.endDate, const LocalDate(2027, 1, 24));

      final midYear = BudgetPeriodCalculator.forDate(
        today: const LocalDate(2026, 5, 10),
        cycleStartDay: 25,
      );
      expect(midYear.startDate, const LocalDate(2026, 4, 25));
      expect(midYear.endDate, const LocalDate(2026, 5, 24));
    });

    test('clamps cycleStartDay 31 on February while preserving March 31', () {
      final janToFeb = BudgetPeriodCalculator.forDate(
        today: const LocalDate(2026, 2, 10),
        cycleStartDay: 31,
      );
      expect(janToFeb.startDate, const LocalDate(2026, 1, 31));
      expect(janToFeb.endDate, const LocalDate(2026, 2, 27));

      final febToMar = BudgetPeriodCalculator.forDate(
        today: const LocalDate(2026, 2, 28),
        cycleStartDay: 31,
      );
      expect(febToMar.startDate, const LocalDate(2026, 2, 28));
      expect(febToMar.endDate, const LocalDate(2026, 3, 30));
    });

    test(
      'computes transitional end date when changing cycleStartDay mid-cycle',
      () {
        // Today is Dec 10, changing to 25 -> current period closes Dec 24
        expect(
          BudgetPeriodCalculator.transitionalEndDate(
            today: const LocalDate(2026, 12, 10),
            newCycleStartDay: 25,
          ),
          const LocalDate(2026, 12, 24),
        );
        // Today is Dec 25, changing to 5 -> next occurrence is Jan 5 -> closes Jan 4
        expect(
          BudgetPeriodCalculator.transitionalEndDate(
            today: const LocalDate(2026, 12, 25),
            newCycleStartDay: 5,
          ),
          const LocalDate(2027, 1, 4),
        );
      },
    );

    test('rejects cycleStartDay outside 1..31', () {
      expect(
        () => BudgetPeriodCalculator.forDate(
          today: const LocalDate(2026, 12, 1),
          cycleStartDay: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => BudgetPeriodCalculator.transitionalEndDate(
          today: const LocalDate(2026, 12, 1),
          newCycleStartDay: 32,
        ),
        throwsArgumentError,
      );
    });
  });
}
