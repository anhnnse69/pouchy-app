import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/utils/money_format.dart';

void main() {
  group('MoneyFormat.formatVnd', () {
    test('formats zero, positive, and negative integer amounts', () {
      expect(MoneyFormat.formatVnd(0), '0 đ');
      expect(MoneyFormat.formatVnd(45000), '45.000 đ');
      expect(MoneyFormat.formatVnd(15000000), '15.000.000 đ');
      expect(MoneyFormat.formatVnd(-30000), '-30.000 đ');
    });
  });
}
