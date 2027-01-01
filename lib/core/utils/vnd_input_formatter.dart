import 'package:flutter/services.dart';
import 'money_format.dart';

/// TextInputFormatter that formats numbers in real-time with thousand separators (e.g. 10.000.000 đ).
class VndInputFormatter extends TextInputFormatter {
  const VndInputFormatter();

  /// Parses digits from formatted or unformatted string into an int.
  static int parseDigits(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final number = parseDigits(newValue.text);
    if (number == 0) {
      return const TextEditingValue(
        text: '0',
        selection: TextSelection.collapsed(offset: 1),
      );
    }

    final formatted = MoneyFormat.formatVnd(number).replaceAll(' đ', '');
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
