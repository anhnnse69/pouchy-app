import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../budgets/domain/budget_period_calculator.dart';

/// Daily income/expense pair for the mobile cashflow trend chart.
final class DailyCashflowPoint {
  const DailyCashflowPoint({
    required this.date,
    required this.income,
    required this.expense,
  });

  final LocalDate date;
  final int income;
  final int expense;
}

/// Aggregated category spending row sorted by descending amount.
final class CategorySpendingItem {
  const CategorySpendingItem({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
  });

  final String categoryId;
  final String categoryName;
  final int amount;
}

/// Pure-Dart cycle financial report computed strictly from the ledger.
final class CycleReportSummary {
  const CycleReportSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.needsAmount,
    required this.wantsAmount,
    required this.savingsAmount,
    required this.categories,
    required this.dailyTrend,
  });

  final int totalIncome;
  final int totalExpense;
  final int needsAmount;
  final int wantsAmount;
  final int savingsAmount;
  final List<CategorySpendingItem> categories;
  final List<DailyCashflowPoint> dailyTrend;

  int get netCashflow => totalIncome - totalExpense;

  int get bucketTotal => needsAmount + wantsAmount + savingsAmount;
}

/// Computes real 50/30/20 allocation, category rankings, and daily cashflow
/// trends using integer arithmetic (`int64` minor units).
abstract final class CycleReportCalculator {
  static CycleReportSummary calculate({
    required List<Transaction> transactions,
    required List<Category> categories,
    BudgetCycleRange? cycleRange,
    String uncategorizedLabel = 'Other',
  }) {
    final categoryById = {for (final c in categories) c.id: c};

    var totalIncome = 0;
    var totalExpense = 0;
    var needsAmount = 0;
    var wantsAmount = 0;
    var savingsAmount = 0;

    final categoryTotals = <String, int>{};
    final incomeByDay = <String, int>{};
    final expenseByDay = <String, int>{};
    final dateByIso = <String, LocalDate>{};

    for (final tx in transactions) {
      final localDate = LocalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(
          tx.occurredAt,
          isUtc: true,
        ).toLocal(),
      );
      if (cycleRange != null &&
          (localDate.compareTo(cycleRange.startDate) < 0 ||
              localDate.compareTo(cycleRange.endDate) > 0)) {
        continue;
      }

      final iso = localDate.toIsoString();
      dateByIso[iso] = localDate;

      if (tx.type == 'income') {
        totalIncome += tx.amount;
        incomeByDay[iso] = (incomeByDay[iso] ?? 0) + tx.amount;
      } else if (tx.type == 'expense') {
        totalExpense += tx.amount;
        expenseByDay[iso] = (expenseByDay[iso] ?? 0) + tx.amount;

        final cat = tx.categoryId == null ? null : categoryById[tx.categoryId!];
        final groupTag = cat?.groupTag ?? 'want';
        if (groupTag == 'essential') {
          needsAmount += tx.amount;
        } else {
          wantsAmount += tx.amount;
        }

        final catKey = tx.categoryId ?? '__uncategorized__';
        categoryTotals[catKey] = (categoryTotals[catKey] ?? 0) + tx.amount;
      } else if (tx.type == 'jar_deposit') {
        // Excluded from totalExpense per PRD H-02/H-03, counted in Savings.
        savingsAmount += tx.amount;
      }
    }

    final sortedCategories =
        categoryTotals.entries
            .map(
              (entry) => CategorySpendingItem(
                categoryId: entry.key,
                categoryName:
                    categoryById[entry.key]?.name ?? uncategorizedLabel,
                amount: entry.value,
              ),
            )
            .toList()
          ..sort((a, b) => b.amount.compareTo(a.amount));

    final activeDays = dateByIso.values.toList()
      ..sort((a, b) => a.compareTo(b));
    final recentDays = activeDays.length > 7
        ? activeDays.sublist(activeDays.length - 7)
        : activeDays;

    final trend = [
      for (final day in recentDays)
        DailyCashflowPoint(
          date: day,
          income: incomeByDay[day.toIsoString()] ?? 0,
          expense: expenseByDay[day.toIsoString()] ?? 0,
        ),
    ];

    return CycleReportSummary(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      needsAmount: needsAmount,
      wantsAmount: wantsAmount,
      savingsAmount: savingsAmount,
      categories: sortedCategories,
      dailyTrend: trend,
    );
  }
}
