/// Timezone-free local calendar date (`YYYY-MM-DD`).
///
/// Used for budget periods, subscription due dates, and trial end dates so
/// timezone shifts never move a billing cycle by a day (PRD H-07).
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  /// Creates a [LocalDate] from a local [DateTime], discarding time-of-day.
  factory LocalDate.fromDateTime(DateTime dt) =>
      LocalDate(dt.year, dt.month, dt.day);

  /// Parses an ISO `YYYY-MM-DD` string.
  factory LocalDate.parse(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) {
      throw FormatException('Expected YYYY-MM-DD, got "$iso"');
    }
    return LocalDate(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Creates a date clamping [preferredDay] (e.g. 29..31) to the last valid
  /// day of [year]/[month] (PRD H-06, H-07).
  factory LocalDate.clamped(int year, int month, int preferredDay) {
    final lastDay = daysInMonth(year, month);
    final clampedDay = preferredDay.clamp(1, lastDay);
    return LocalDate(year, month, clampedDay);
  }

  /// Number of calendar days in [year]/[month].
  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  /// Inclusive count of calendar days from `this` through [other].
  int daysUntilInclusive(LocalDate other) =>
      DateTime.utc(
        other.year,
        other.month,
        other.day,
      ).difference(DateTime.utc(year, month, day)).inDays +
      1;

  /// Formats as `YYYY-MM-DD` for SQLite storage.
  String toIsoString() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      year == other.year &&
      month == other.month &&
      day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}
