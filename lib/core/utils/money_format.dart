/// Formats integer minor-unit amounts without floating-point arithmetic.
///
/// All monetary values in Pouchy are `int` (int64) minor units (e.g. VND = 1 đ).
abstract final class MoneyFormat {
  static const maskedVnd = '•••••• đ';

  /// Formats [amount] in VND with dot thousand separators (e.g. `45.000 đ`).
  static String formatVnd(int amount) {
    final negative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }

    return '${negative ? '-' : ''}$buffer đ';
  }
}
