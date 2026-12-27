/// Budget health classification distinguishing the three over-budget states
/// required by PRD v1.2 (H-01).
enum BudgetHealthStatus { normal, overToday, projectedOverCycle, overCycle }

/// Inputs for the two-step Daily Safe-to-Spend calculation (PRD H-01, H-02, H-04).
///
/// All monetary fields are `int` minor units (VND).
final class DailySafeToSpendInput {
  const DailySafeToSpendInput({
    required this.cycleBudget,
    required this.remainingDays,
    this.fullCycleFixedExpenses = 0,
    this.postedFixedExpenses = 0,
    this.priorDaysDailyExpenses = 0,
    this.priorDaysPiggyDrops = 0,
    this.todayDailyExpenses = 0,
    this.todayPiggyDrops = 0,
  });

  final int cycleBudget;

  /// Remaining calendar days in the active cycle including today (must be >= 1).
  final int remainingDays;

  /// All non-skipped fixed/subscription expenses for the cycle (actual if
  /// posted, expected if pending/overdue).
  final int fullCycleFixedExpenses;

  /// Subset of fixed expenses already posted (used to distinguish actual cycle
  /// overspend from projected cycle overspend).
  final int postedFixedExpenses;

  /// Prior days' non-fixed expenses minus `jar_funded_amount`.
  final int priorDaysDailyExpenses;

  /// Prior days' `jar_deposit` entries with `counts_toward_budget == 1`.
  final int priorDaysPiggyDrops;

  /// Today's non-fixed expenses minus `jar_funded_amount`.
  final int todayDailyExpenses;

  /// Today's `jar_deposit` entries with `counts_toward_budget == 1`.
  final int todayPiggyDrops;
}

/// Result of [DailySafeToSpendCalculator.calculate].
final class DailySafeToSpendResult {
  const DailySafeToSpendResult({
    required this.dailyLimit,
    required this.safeToSpendToday,
    required this.status,
    required this.overspendAmount,
  });

  /// Fixed limit computed at the start of today (Step 1). Always >= 0.
  final int dailyLimit;

  /// Remaining amount for today (Step 2). May be negative when overspent today;
  /// UI clamps displayed hero value to `0` while showing [overspendAmount].
  final int safeToSpendToday;

  final BudgetHealthStatus status;

  /// Positive magnitude of overspend when [status] != [BudgetHealthStatus.normal].
  final int overspendAmount;
}

/// Pure-Dart implementation of the two-step Daily Safe-to-Spend formula
/// verified against PRD Appendix A (T1–T10).
abstract final class DailySafeToSpendCalculator {
  static DailySafeToSpendResult calculate(DailySafeToSpendInput input) {
    if (input.remainingDays < 1) {
      throw ArgumentError.value(
        input.remainingDays,
        'remainingDays',
        'Must be >= 1 (includes today)',
      );
    }

    // Step 1: Start-of-day distributable pool & fixed daily limit.
    final distributablePool =
        input.cycleBudget -
        input.fullCycleFixedExpenses -
        input.priorDaysDailyExpenses -
        input.priorDaysPiggyDrops;

    final dailyLimit = distributablePool <= 0
        ? 0
        : distributablePool ~/ input.remainingDays;

    // Step 2: Subtract today's daily spending and budget-counted piggy drops.
    final safeToSpendToday =
        dailyLimit - input.todayDailyExpenses - input.todayPiggyDrops;

    // Classify over-budget state: actual cycle > projected cycle > today.
    final actualCycleOutflow =
        input.postedFixedExpenses +
        input.priorDaysDailyExpenses +
        input.priorDaysPiggyDrops +
        input.todayDailyExpenses +
        input.todayPiggyDrops;

    if (actualCycleOutflow > input.cycleBudget) {
      return DailySafeToSpendResult(
        dailyLimit: dailyLimit,
        safeToSpendToday: safeToSpendToday,
        status: BudgetHealthStatus.overCycle,
        overspendAmount: actualCycleOutflow - input.cycleBudget,
      );
    }

    final projectedCycleOutflow =
        input.fullCycleFixedExpenses +
        input.priorDaysDailyExpenses +
        input.priorDaysPiggyDrops +
        input.todayDailyExpenses +
        input.todayPiggyDrops;

    if (projectedCycleOutflow > input.cycleBudget) {
      return DailySafeToSpendResult(
        dailyLimit: dailyLimit,
        safeToSpendToday: safeToSpendToday,
        status: BudgetHealthStatus.projectedOverCycle,
        overspendAmount: projectedCycleOutflow - input.cycleBudget,
      );
    }

    if (safeToSpendToday < 0) {
      return DailySafeToSpendResult(
        dailyLimit: dailyLimit,
        safeToSpendToday: safeToSpendToday,
        status: BudgetHealthStatus.overToday,
        overspendAmount: -safeToSpendToday,
      );
    }

    return DailySafeToSpendResult(
      dailyLimit: dailyLimit,
      safeToSpendToday: safeToSpendToday,
      status: BudgetHealthStatus.normal,
      overspendAmount: 0,
    );
  }
}
