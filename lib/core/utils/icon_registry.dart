import 'package:flutter/material.dart';

/// Maps persisted `icon_key` strings to a single unified Material Icons set.
abstract final class IconRegistry {
  static IconData forKey(String key) {
    return switch (key) {
      'coffee' => Icons.coffee_outlined,
      'parking' => Icons.local_parking_rounded,
      'food' => Icons.restaurant_outlined,
      'transport' => Icons.directions_bike_outlined,
      'home' => Icons.home_outlined,
      'school' => Icons.school_outlined,
      'tools' => Icons.handyman_outlined,
      'income' => Icons.payments_outlined,
      'cash' => Icons.payments_outlined,
      'bank' => Icons.account_balance_outlined,
      'ewallet' => Icons.smartphone_outlined,
      'shield' => Icons.shield_outlined,
      'piggy' => Icons.savings_outlined,
      'bundle' => Icons.category_outlined,
      _ => Icons.label_outline_rounded,
    };
  }
}
