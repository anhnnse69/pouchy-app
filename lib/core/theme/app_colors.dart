import 'package:flutter/material.dart';

/// Pouchy brand and semantic color palette aligned with `design-system/MASTER.md`.
///
/// All normal text pairs meet WCAG AA (>= 4.5:1) in both Light and Dark modes.
abstract final class AppColors {
  // Light mode brand & surfaces
  static const primaryDeepTealLight = Color(0xFF124B5B);
  static const primaryContainerLight = Color(0xFFD7F2E8);
  static const onPrimaryContainerLight = Color(0xFF0B333E);
  static const primaryMintLight = Color(0xFF1B7A58);
  static const accentGoldLight = Color(0xFFF7C948);
  static const ribbonCreamLight = Color(0xFFFFF6E0);

  static const surfaceBgLight = Color(0xFFF5F9F7);
  static const cardBgLight = Color(0xFFFFFFFF);
  static const surfaceLowLight = Color(0xFFEEF5F2);
  static const surfaceHighLight = Color(0xFFE3EEE9);
  static const borderLight = Color(0xFFD8E4E8);

  static const textPrimaryLight = Color(0xFF102A33);
  static const textSecondaryLight = Color(0xFF4A6570);

  // Light mode financial intent & 50/30/20 buckets
  static const bucketNeedsLight = Color(0xFF124B5B);
  static const bucketNeedsContainerLight = Color(0xFFE0F2F1);
  static const bucketWantsLight = Color(0xFFB45309);
  static const bucketWantsContainerLight = Color(0xFFFEF3C7);
  static const bucketSavingsLight = Color(0xFF0369A1);
  static const bucketSavingsContainerLight = Color(0xFFE0F2FE);
  static const sproutGreenLight = Color(0xFF047857);
  static const sproutGreenContainerLight = Color(0xFFD1FAE5);
  static const warningAmberLight = Color(0xFFB45309);
  static const warningAmberContainerLight = Color(0xFFFEF3C7);
  static const dangerCoralLight = Color(0xFFC81E1E);
  static const dangerCoralContainerLight = Color(0xFFFEE2E2);

  // Dark mode brand & surfaces
  static const primaryDeepTealDark = Color(0xFF5CD6A0);
  static const primaryContainerDark = Color(0xFF163A43);
  static const onPrimaryContainerDark = Color(0xFFC7F7E1);
  static const primaryMintDark = Color(0xFF7EE5B5);
  static const accentGoldDark = Color(0xFFFFD666);

  static const surfaceBgDark = Color(0xFF0D171A);
  static const cardBgDark = Color(0xFF142227);
  static const surfaceLowDark = Color(0xFF1B2C32);
  static const surfaceHighDark = Color(0xFF233840);
  static const borderDark = Color(0xFF243940);

  static const textPrimaryDark = Color(0xFFECF6F3);
  static const textSecondaryDark = Color(0xFF93ADB6);

  // Dark mode financial intent & 50/30/20 buckets
  static const bucketNeedsDark = Color(0xFF5CD6A0);
  static const bucketNeedsContainerDark = Color(0xFF143533);
  static const bucketWantsDark = Color(0xFFFBBF24);
  static const bucketWantsContainerDark = Color(0xFF3A2C12);
  static const bucketSavingsDark = Color(0xFF38BDF8);
  static const bucketSavingsContainerDark = Color(0xFF122E40);
  static const sproutGreenDark = Color(0xFF34D399);
  static const sproutGreenContainerDark = Color(0xFF103329);
  static const warningAmberDark = Color(0xFFFBBF24);
  static const warningAmberContainerDark = Color(0xFF3A2C12);
  static const dangerCoralDark = Color(0xFFFF7676);
  static const dangerCoralContainerDark = Color(0xFF3D1A1D);

  // Hero card gradients (restrained, Deep Teal or Coral Warning only)
  static const heroNormalStartLight = Color(0xFF124B5B);
  static const heroNormalEndLight = Color(0xFF1A6A73);
  static const heroNormalStartDark = Color(0xFF103945);
  static const heroNormalEndDark = Color(0xFF1B555D);

  static const heroWarningStartLight = Color(0xFF991B1B);
  static const heroWarningEndLight = Color(0xFFC81E1E);
  static const heroWarningStartDark = Color(0xFF7F1D1D);
  static const heroWarningEndDark = Color(0xFFB91C1C);

  // Splash subtle background tints
  static const splashStartLight = Color(0xFFE4F6EE);
  static const splashMidDark = Color(0xFF132930);
}
