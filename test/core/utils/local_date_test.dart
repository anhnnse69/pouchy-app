import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/utils/local_date.dart';

void main() {
  group('LocalDate', () {
    test('parses, formats, and converts from DateTime', () {
      final parsed = LocalDate.parse('2026-12-27');
      expect(parsed, const LocalDate(2026, 12, 27));
      expect(parsed.toIsoString(), '2026-12-27');
      expect(parsed.toString(), '2026-12-27');
      expect(LocalDate.fromDateTime(DateTime(2026, 12, 27, 23, 59)), parsed);
      expect(parsed.hashCode, const LocalDate(2026, 12, 27).hashCode);
    });

    test('throws FormatException on invalid ISO string', () {
      expect(() => LocalDate.parse('2026/12/27'), throwsFormatException);
    });

    test('clamps day 29..31 on shorter months', () {
      expect(LocalDate.clamped(2026, 2, 31), const LocalDate(2026, 2, 28));
      expect(LocalDate.clamped(2024, 2, 31), const LocalDate(2024, 2, 29));
      expect(LocalDate.clamped(2026, 4, 31), const LocalDate(2026, 4, 30));
    });

    test('compares across year, month, and day', () {
      const base = LocalDate(2026, 6, 15);
      expect(base.compareTo(const LocalDate(2027, 1, 1)), lessThan(0));
      expect(base.compareTo(const LocalDate(2026, 7, 1)), lessThan(0));
      expect(base.compareTo(const LocalDate(2026, 6, 16)), lessThan(0));
      expect(base.compareTo(const LocalDate(2026, 6, 15)), 0);
    });

    test('computes inclusive remaining days across month boundaries', () {
      // Payday cycle 25th: Dec 26, 2026 -> Jan 24, 2027 = 30 days (PRD H-07)
      const today = LocalDate(2026, 12, 26);
      const cycleEnd = LocalDate(2027, 1, 24);
      expect(today.daysUntilInclusive(cycleEnd), 30);
    });
  });
}
