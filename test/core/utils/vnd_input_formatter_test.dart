import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/utils/vnd_input_formatter.dart';

void main() {
  const formatter = VndInputFormatter();

  group('VndInputFormatter', () {
    test('parseDigits extracts integer from formatted and noisy strings', () {
      expect(VndInputFormatter.parseDigits(''), 0);
      expect(VndInputFormatter.parseDigits('0'), 0);
      expect(VndInputFormatter.parseDigits('10.000.000 đ'), 10000000);
      expect(VndInputFormatter.parseDigits('abc 45,500vnd'), 45500);
    });

    test('formats live input with dot thousand separators and end cursor', () {
      const empty = TextEditingValue.empty;

      final resEmpty = formatter.formatEditUpdate(empty, empty);
      expect(resEmpty.text, '');

      final resZero = formatter.formatEditUpdate(
        empty,
        const TextEditingValue(text: '000'),
      );
      expect(resZero.text, '0');
      expect(resZero.selection.baseOffset, 1);

      final resFormatted = formatter.formatEditUpdate(
        empty,
        const TextEditingValue(text: '1500000'),
      );
      expect(resFormatted.text, '1.500.000');
      expect(resFormatted.selection.baseOffset, 9);
    });
  });
}
