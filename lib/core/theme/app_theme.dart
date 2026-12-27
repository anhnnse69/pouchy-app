import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Material 3 Light and Dark themes for Pouchy (Playful Calm Finance).
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    primary: AppColors.primaryDeepTealLight,
    onPrimary: Colors.white,
    secondary: AppColors.primaryMintLight,
    onSecondary: AppColors.textPrimaryLight,
    tertiary: AppColors.accentGoldLight,
    surface: AppColors.surfaceBgLight,
    card: AppColors.cardBgLight,
    error: AppColors.dangerCoralLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    primary: AppColors.primaryDeepTealDark,
    onPrimary: AppColors.surfaceBgDark,
    secondary: AppColors.primaryMintDark,
    onSecondary: AppColors.surfaceBgDark,
    tertiary: AppColors.accentGoldDark,
    surface: AppColors.surfaceBgDark,
    card: AppColors.cardBgDark,
    error: AppColors.dangerCoralDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color secondary,
    required Color onSecondary,
    required Color tertiary,
    required Color surface,
    required Color card,
    required Color error,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      tertiary: tertiary,
      onTertiary: textPrimary,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerLowest: card,
      onSurfaceVariant: textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surface,
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
      ),
    );
  }
}
