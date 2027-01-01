import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';

/// Pure-Dart schedule generator and price-history resolver for recurring
/// subscriptions (PRD H-06).
abstract final class SubscriptionSchedule {
  /// Deterministic occurrence ID preventing duplicates after long absences
  /// or multi-device backup restores (PRD H-06).
  static String occurrenceId(String subscriptionId, LocalDate dueDate) =>
      'occ_${subscriptionId}_${dueDate.toIsoString()}';

  /// Generates all due dates for [subscription] within `[fromDate, upToDate]`.
  ///
  /// Preserves `billingDay` (1..31) across shorter months via [LocalDate.clamped]
  /// (`Jan 31 -> Feb 28 -> Mar 31`).
  static List<LocalDate> generateDueDates({
    required Subscription subscription,
    required LocalDate fromDate,
    required LocalDate upToDate,
  }) {
    if (fromDate.compareTo(upToDate) > 0) return const [];
    final interval = subscription.intervalValue < 1
        ? 1
        : subscription.intervalValue;
    final anchorDay = subscription.billingDay ?? fromDate.day;

    var cursor = _firstDueOnOrAfter(
      cycle: subscription.billingCycle,
      anchorDay: anchorDay,
      fromDate: fromDate,
    );

    final dates = <LocalDate>[];
    while (cursor.compareTo(upToDate) <= 0) {
      dates.add(cursor);
      cursor = _advance(
        current: cursor,
        cycle: subscription.billingCycle,
        interval: interval,
        anchorDay: anchorDay,
      );
    }
    return dates;
  }

  /// Resolves the expected amount for [dueDate] from [priceHistory]: picks the
  /// latest history entry with `effectiveFrom <= dueDate`, or falls back to
  /// [defaultAmount].
  static int resolveExpectedAmount({
    required int defaultAmount,
    required List<SubscriptionPriceHistoryData> priceHistory,
    required LocalDate dueDate,
  }) {
    final targetIso = dueDate.toIsoString();
    SubscriptionPriceHistoryData? best;
    for (final entry in priceHistory) {
      if (entry.effectiveFrom.compareTo(targetIso) <= 0) {
        if (best == null ||
            entry.effectiveFrom.compareTo(best.effectiveFrom) > 0 ||
            (entry.effectiveFrom == best.effectiveFrom &&
                entry.createdAt > best.createdAt)) {
          best = entry;
        }
      }
    }
    return best?.newAmount ?? defaultAmount;
  }

  static LocalDate _firstDueOnOrAfter({
    required String cycle,
    required int anchorDay,
    required LocalDate fromDate,
  }) {
    if (cycle == 'daily' || cycle == 'weekly') {
      return fromDate;
    }
    final candidate = LocalDate.clamped(
      fromDate.year,
      fromDate.month,
      anchorDay,
    );
    if (candidate.compareTo(fromDate) >= 0) {
      return candidate;
    }
    return _addMonthsClamped(fromDate.year, fromDate.month, 1, anchorDay);
  }

  static LocalDate _advance({
    required LocalDate current,
    required String cycle,
    required int interval,
    required int anchorDay,
  }) {
    switch (cycle) {
      case 'daily':
        final dt = DateTime.utc(
          current.year,
          current.month,
          current.day,
        ).add(Duration(days: interval));
        return LocalDate(dt.year, dt.month, dt.day);
      case 'weekly':
        final dt = DateTime.utc(
          current.year,
          current.month,
          current.day,
        ).add(Duration(days: 7 * interval));
        return LocalDate(dt.year, dt.month, dt.day);
      case 'monthly':
        return _addMonthsClamped(
          current.year,
          current.month,
          interval,
          anchorDay,
        );
      case 'quarterly':
        return _addMonthsClamped(
          current.year,
          current.month,
          3 * interval,
          anchorDay,
        );
      case 'yearly':
        return LocalDate.clamped(
          current.year + interval,
          current.month,
          anchorDay,
        );
      default:
        throw ArgumentError.value(cycle, 'billingCycle', 'Unsupported cycle');
    }
  }

  static LocalDate _addMonthsClamped(
    int year,
    int month,
    int monthsToAdd,
    int anchorDay,
  ) {
    final zeroBased = (month - 1) + monthsToAdd;
    final nextYear = year + (zeroBased ~/ 12);
    final nextMonth = (zeroBased % 12) + 1;
    return LocalDate.clamped(nextYear, nextMonth, anchorDay);
  }
}
