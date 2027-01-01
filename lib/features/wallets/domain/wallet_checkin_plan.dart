import '../../../core/utils/local_date.dart';

/// How a wallet balance check-in difference should be reconciled (PRD H-05).
enum CheckinResolution {
  /// `diff == 0` — record checkpoint only, no ledger transaction.
  none,

  /// Adjust balance only (`adjust_in` / `adjust_out`), excluded from reports.
  adjustOnly,

  /// Record `diff > 0` as bundled expense(s) in "Daily Living (Bundled)".
  bundledExpense,

  /// Record `diff < 0` as forgotten income (`income`).
  forgottenIncome,
}

/// One day's split slice when a check-in spans 2–7 days (PRD H-05).
final class CheckinBundleSlice {
  const CheckinBundleSlice({required this.date, required this.amount});

  final LocalDate date;
  final int amount;
}

/// Pure-Dart reconciliation plan computed before writing to SQLite.
final class WalletCheckinPlan {
  const WalletCheckinPlan({
    required this.ledgerRealBalance,
    required this.reportedBalance,
    required this.diff,
    required this.isFirstCheckin,
    required this.daysSinceLastCheckin,
    required this.recommendedResolution,
    required this.isUnusuallyLarge,
    required this.isLongGap,
    required this.needsNegativeDiffChoice,
    required this.bundleSlices,
  });

  final int ledgerRealBalance;
  final int reportedBalance;

  /// `ledgerRealBalance - reportedBalance`. Positive means money was spent.
  final int diff;
  final bool isFirstCheckin;
  final int daysSinceLastCheckin;
  final CheckinResolution recommendedResolution;
  final bool isUnusuallyLarge;
  final bool isLongGap;
  final bool needsNegativeDiffChoice;

  /// Pre-computed daily slices when [CheckinResolution.bundledExpense] is used.
  final List<CheckinBundleSlice> bundleSlices;
}

/// Pure-Dart planner implementing all PRD H-05 Balance Check-in rules.
abstract final class WalletCheckinPlanner {
  /// Computes the reconciliation plan for a wallet check-in.
  static WalletCheckinPlan plan({
    required int ledgerRealBalance,
    required int reportedBalance,
    required LocalDate today,
    LocalDate? lastCheckpointDate,
    int dailyLimit = 0,
  }) {
    final diff = ledgerRealBalance - reportedBalance;
    final isFirst = lastCheckpointDate == null;
    final daysGap = isFirst
        ? 1
        : _daysBetween(lastCheckpointDate, today).clamp(1, 3650);

    if (diff == 0) {
      return WalletCheckinPlan(
        ledgerRealBalance: ledgerRealBalance,
        reportedBalance: reportedBalance,
        diff: 0,
        isFirstCheckin: isFirst,
        daysSinceLastCheckin: daysGap,
        recommendedResolution: CheckinResolution.none,
        isUnusuallyLarge: false,
        isLongGap: false,
        needsNegativeDiffChoice: false,
        bundleSlices: const [],
      );
    }

    if (isFirst) {
      return WalletCheckinPlan(
        ledgerRealBalance: ledgerRealBalance,
        reportedBalance: reportedBalance,
        diff: diff,
        isFirstCheckin: true,
        daysSinceLastCheckin: 1,
        recommendedResolution: CheckinResolution.adjustOnly,
        isUnusuallyLarge: false,
        isLongGap: false,
        needsNegativeDiffChoice: false,
        bundleSlices: const [],
      );
    }

    if (diff < 0) {
      return WalletCheckinPlan(
        ledgerRealBalance: ledgerRealBalance,
        reportedBalance: reportedBalance,
        diff: diff,
        isFirstCheckin: false,
        daysSinceLastCheckin: daysGap,
        recommendedResolution: CheckinResolution.adjustOnly,
        isUnusuallyLarge: false,
        isLongGap: false,
        needsNegativeDiffChoice: true,
        bundleSlices: const [],
      );
    }

    // diff > 0 on subsequent check-in
    final isLarge = dailyLimit > 0 && diff > dailyLimit * 2;
    final isLongGap = daysGap > 7;
    final slices = splitBundleAcrossDays(
      totalAmount: diff,
      today: today,
      daysGap: daysGap,
    );

    return WalletCheckinPlan(
      ledgerRealBalance: ledgerRealBalance,
      reportedBalance: reportedBalance,
      diff: diff,
      isFirstCheckin: false,
      daysSinceLastCheckin: daysGap,
      recommendedResolution: isLongGap
          ? CheckinResolution.adjustOnly
          : CheckinResolution.bundledExpense,
      isUnusuallyLarge: isLarge,
      isLongGap: isLongGap,
      needsNegativeDiffChoice: false,
      bundleSlices: slices,
    );
  }

  /// Splits [totalAmount] evenly across 2–7 days (remainder on [today]);
  /// for 1 day or >7 days returns a single slice on [today] (PRD H-05).
  static List<CheckinBundleSlice> splitBundleAcrossDays({
    required int totalAmount,
    required LocalDate today,
    required int daysGap,
  }) {
    if (totalAmount <= 0) return const [];
    if (daysGap < 2 || daysGap > 7) {
      return [CheckinBundleSlice(date: today, amount: totalAmount)];
    }

    final base = totalAmount ~/ daysGap;
    final remainder = totalAmount % daysGap;
    final todayDt = DateTime.utc(today.year, today.month, today.day);
    final slices = <CheckinBundleSlice>[];

    for (var i = 0; i < daysGap; i++) {
      final offset = daysGap - 1 - i;
      final d = todayDt.subtract(Duration(days: offset));
      final amount = i == daysGap - 1 ? base + remainder : base;
      if (amount > 0) {
        slices.add(
          CheckinBundleSlice(
            date: LocalDate(d.year, d.month, d.day),
            amount: amount,
          ),
        );
      }
    }
    return slices;
  }

  static int _daysBetween(LocalDate from, LocalDate to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }
}
