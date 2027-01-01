import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/budgets/domain/budget_period_calculator.dart';
import 'package:pouchy_app/features/reports/domain/cycle_report_calculator.dart';

void main() {
  test(
    'computes real 50/30/20 buckets, excludes jar_deposit from expense, and ranks categories',
    () {
      const categories = [
        Category(
          id: 'c_food',
          name: 'Food',
          type: 'expense',
          iconKey: 'food',
          colorHex: '#124B5B',
          groupTag: 'essential',
          isSystem: 0,
          usageCount: 1,
          sortOrder: 0,
          createdAt: 1,
          updatedAt: 1,
        ),
        Category(
          id: 'c_coffee',
          name: 'Coffee',
          type: 'expense',
          iconKey: 'coffee',
          colorHex: '#B45309',
          groupTag: 'want',
          isSystem: 0,
          usageCount: 1,
          sortOrder: 1,
          createdAt: 1,
          updatedAt: 1,
        ),
      ];

      final day1 = DateTime(2026, 5, 2, 10).toUtc().millisecondsSinceEpoch;
      final day2 = DateTime(2026, 5, 3, 12).toUtc().millisecondsSinceEpoch;
      final outside = DateTime(2026, 4, 20, 9).toUtc().millisecondsSinceEpoch;

      final txs = [
        Transaction(
          id: 't1',
          type: 'income',
          amount: 10000000,
          jarFundedAmount: 0,
          countsTowardBudget: 0,
          currencyCode: 'VND',
          walletId: 'w1',
          note: 'Salary',
          occurredAt: day1,
          entryMode: 'itemized',
          inputSource: 'manual',
          createdAt: day1,
          updatedAt: day1,
        ),
        Transaction(
          id: 't2',
          type: 'expense',
          amount: 500000,
          jarFundedAmount: 0,
          countsTowardBudget: 0,
          currencyCode: 'VND',
          walletId: 'w1',
          categoryId: 'c_food',
          note: 'Groceries',
          occurredAt: day1,
          entryMode: 'itemized',
          inputSource: 'manual',
          createdAt: day1,
          updatedAt: day1,
        ),
        Transaction(
          id: 't3',
          type: 'expense',
          amount: 120000,
          jarFundedAmount: 0,
          countsTowardBudget: 0,
          currencyCode: 'VND',
          walletId: 'w1',
          categoryId: 'c_coffee',
          note: 'Coffee',
          occurredAt: day2,
          entryMode: 'itemized',
          inputSource: 'manual',
          createdAt: day2,
          updatedAt: day2,
        ),
        Transaction(
          id: 't4',
          type: 'jar_deposit',
          amount: 1000000,
          jarFundedAmount: 0,
          countsTowardBudget: 1,
          currencyCode: 'VND',
          walletId: 'w1',
          jarId: 'j1',
          note: 'Emergency',
          occurredAt: day2,
          entryMode: 'piggy_drop',
          inputSource: 'manual',
          createdAt: day2,
          updatedAt: day2,
        ),
        Transaction(
          id: 't_out',
          type: 'expense',
          amount: 999999,
          jarFundedAmount: 0,
          countsTowardBudget: 0,
          currencyCode: 'VND',
          walletId: 'w1',
          categoryId: 'c_food',
          note: 'Last month',
          occurredAt: outside,
          entryMode: 'itemized',
          inputSource: 'manual',
          createdAt: outside,
          updatedAt: outside,
        ),
      ];

      final report = CycleReportCalculator.calculate(
        transactions: txs,
        categories: categories,
        cycleRange: const BudgetCycleRange(
          startDate: LocalDate(2026, 5, 1),
          endDate: LocalDate(2026, 5, 31),
        ),
      );

      expect(report.totalIncome, 10000000);
      expect(report.totalExpense, 620000);
      expect(report.netCashflow, 9380000);
      expect(report.needsAmount, 500000);
      expect(report.wantsAmount, 120000);
      expect(report.savingsAmount, 1000000);
      expect(report.categories.first.categoryId, 'c_food');
      expect(report.categories.last.categoryId, 'c_coffee');
      expect(report.bucketTotal, 1620000);
      expect(report.dailyTrend.length, 2);
    },
  );

  test('caps dailyTrend to the 7 most recent active days', () {
    final txs = [
      for (var day = 1; day <= 9; day++)
        Transaction(
          id: 't_$day',
          type: 'expense',
          amount: day * 10000,
          jarFundedAmount: 0,
          countsTowardBudget: 0,
          currencyCode: 'VND',
          walletId: 'w1',
          note: 'Day $day',
          occurredAt: DateTime(2026, 5, day, 10).toUtc().millisecondsSinceEpoch,
          entryMode: 'itemized',
          inputSource: 'manual',
          createdAt: 1,
          updatedAt: 1,
        ),
    ];

    final report = CycleReportCalculator.calculate(
      transactions: txs,
      categories: const [],
    );

    expect(report.dailyTrend, hasLength(7));
    expect(report.dailyTrend.first.date, const LocalDate(2026, 5, 3));
    expect(report.dailyTrend.last.date, const LocalDate(2026, 5, 9));
  });
}
