import 'package:flutter/material.dart';

/// Pouchy brand color tokens tuned for WCAG AA contrast in Light and Dark modes.
abstract final class AppColors {
  // Light mode tokens
  static const primaryMintLight = Color(0xFF7EE5B5);
  static const primaryDeepTealLight = Color(0xFF124B5B);
  static const accentGoldLight = Color(0xFFF7C948);
  static const sproutGreenLight = Color(0xFF63C76A);
  static const ribbonCreamLight = Color(0xFFFFF6E0);
  static const surfaceBgLight = Color(0xFFF7FAF8);
  static const cardBgLight = Color(0xFFFFFFFF);
  static const warningAmberLight = Color(0xFFF59E0B);
  static const dangerCoralLight = Color(0xFFEF5A5A);
  static const textPrimaryLight = Color(0xFF102A33);
  static const textSecondaryLight = Color(0xFF5C747D);

  // Dark mode tokens
  static const primaryMintDark = Color(0xFF5CD6A0);
  static const primaryDeepTealDark = Color(0xFFA8F0CE);
  static const accentGoldDark = Color(0xFFFFD666);
  static const sproutGreenDark = Color(0xFF7ADF81);
  static const ribbonCreamDark = Color(0xFF2B2A24);
  static const surfaceBgDark = Color(0xFF0F1A1D);
  static const cardBgDark = Color(0xFF16252A);
  static const warningAmberDark = Color(0xFFFBBF24);
  static const dangerCoralDark = Color(0xFFFF7676);
  static const textPrimaryDark = Color(0xFFECF6F3);
  static const textSecondaryDark = Color(0xFF8FA8B0);
}
