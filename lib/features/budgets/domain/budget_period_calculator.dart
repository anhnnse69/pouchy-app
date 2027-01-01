import '../../../core/utils/local_date.dart';

/// Inclusive local-date bounds for a single budget cycle (PRD H-07).
final class BudgetCycleRange {
  const BudgetCycleRange({required this.startDate, required this.endDate});

  final LocalDate startDate;
  final LocalDate endDate;

  /// Remaining calendar days including [today] (always >= 1 inside the cycle).
  int remainingDaysFrom(LocalDate today) {
    final days = today.daysUntilInclusive(endDate);
    return days < 1 ? 1 : days;
  }

  @override
  bool operator ==(Object other) =>
      other is BudgetCycleRange &&
      startDate == other.startDate &&
      endDate == other.endDate;

  @override
  int get hashCode => Object.hash(startDate, endDate);
}

/// Pure-Dart calculator for local-date budget cycles (PRD H-07).
///
/// Days 29–31 clamp to month-end on shorter months while preserving the user's
/// preferred [cycleStartDay] for future months (e.g. Jan 31 -> Feb 28 -> Mar 31).
abstract final class BudgetPeriodCalculator {
  /// Returns the active [BudgetCycleRange] containing [today].
  static BudgetCycleRange forDate({
    required LocalDate today,
    required int cycleStartDay,
  }) {
    _validateStartDay(cycleStartDay);

    final thisMonthStart = LocalDate.clamped(
      today.year,
      today.month,
      cycleStartDay,
    );

    final LocalDate start;
    final LocalDate nextStart;

    if (today.compareTo(thisMonthStart) >= 0) {
      start = thisMonthStart;
      final nextMonth = _addOneMonth(today.year, today.month);
      nextStart = LocalDate.clamped(nextMonth.$1, nextMonth.$2, cycleStartDay);
    } else {
      final prevMonth = _subtractOneMonth(today.year, today.month);
      start = LocalDate.clamped(prevMonth.$1, prevMonth.$2, cycleStartDay);
      nextStart = thisMonthStart;
    }

    return BudgetCycleRange(startDate: start, endDate: _previousDay(nextStart));
  }

  /// Computes the closing date of the current cycle when the user changes
  /// `cycle_start_day` mid-cycle: ends right before the next occurrence of
  /// [newCycleStartDay] strictly after [today] (PRD H-07).
  static LocalDate transitionalEndDate({
    required LocalDate today,
    required int newCycleStartDay,
  }) {
    _validateStartDay(newCycleStartDay);

    final thisMonthCandidate = LocalDate.clamped(
      today.year,
      today.month,
      newCycleStartDay,
    );

    final nextStart = thisMonthCandidate.compareTo(today) > 0
        ? thisMonthCandidate
        : _clampedNextMonth(today.year, today.month, newCycleStartDay);

    return _previousDay(nextStart);
  }

  static void _validateStartDay(int day) {
    if (day < 1 || day > 31) {
      throw ArgumentError.value(day, 'cycleStartDay', 'Must be in 1..31');
    }
  }

  static LocalDate _clampedNextMonth(int year, int month, int preferredDay) {
    final next = _addOneMonth(year, month);
    return LocalDate.clamped(next.$1, next.$2, preferredDay);
  }

  static (int, int) _addOneMonth(int year, int month) =>
      month == 12 ? (year + 1, 1) : (year, month + 1);

  static (int, int) _subtractOneMonth(int year, int month) =>
      month == 1 ? (year - 1, 12) : (year, month - 1);

  static LocalDate _previousDay(LocalDate date) {
    final prev = DateTime.utc(date.year, date.month, date.day - 1);
    return LocalDate(prev.year, prev.month, prev.day);
  }
}
