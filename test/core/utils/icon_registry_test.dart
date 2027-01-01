import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/utils/icon_registry.dart';

void main() {
  test('IconRegistry maps all known keys and falls back safely', () {
    const keys = [
      'coffee',
      'parking',
      'food',
      'transport',
      'home',
      'school',
      'tools',
      'income',
      'cash',
      'bank',
      'ewallet',
      'shield',
      'piggy',
      'bundle',
      'unknown_key',
    ];
    for (final key in keys) {
      expect(IconRegistry.forKey(key), isA<IconData>());
    }
    expect(IconRegistry.forKey('unknown_key'), Icons.label_outline_rounded);
  });
}
