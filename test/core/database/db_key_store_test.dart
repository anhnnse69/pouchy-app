import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/db_key_store.dart';

void main() {
  group('generateHexKey256', () {
    test('produces a valid 64-character lowercase hex key', () {
      final key = generateHexKey256();
      expect(key.length, 64);
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(key), isTrue);
    });

    test('is deterministic when a seeded Random is supplied', () {
      final a = generateHexKey256(Random(42));
      final b = generateHexKey256(Random(42));
      expect(a, b);
    });
  });
}
