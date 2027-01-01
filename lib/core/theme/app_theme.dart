import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'pouchy_semantic_colors.dart';

/// Material 3 Warm Organic Paper-Craft Light & Dark themes for Pouchy.
///
/// Uses `Cabin` for display/headings/money and `Open Sans` for body/labels
/// with full Vietnamese diacritic support.
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepLeafGreenLight,
      onPrimary: AppColors.cardWarmWhiteLight,
      primaryContainer: AppColors.mintSageLight,
      onPrimaryContainer: AppColors.onMintSageLight,
      secondary: AppColors.oliveLeafLight,
      onSecondary: AppColors.cardWarmWhiteLight,
      tertiary: AppColors.warmApricotLight,
      onTertiary: AppColors.darkInkLight,
      error: AppColors.dangerLight,
      onError: AppColors.cardWarmWhiteLight,
      surface: AppColors.creamPaperLight,
      onSurface: AppColors.darkInkLight,
      surfaceContainerLowest: AppColors.cardWarmWhiteLight,
      surfaceContainerLow: AppColors.tonalRecessedLight,
      surfaceContainerHigh: AppColors.tonalTrackLight,
      onSurfaceVariant: AppColors.mutedInkLight,
      outline: AppColors.subtleBorderLight,
      outlineVariant: AppColors.subtleBorderLight,
    ),
    semantics: PouchySemanticColors.light,
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.mintLeafDark,
      onPrimary: AppColors.onMintLeafDark,
      primaryContainer: AppColors.mintSageDark,
      onPrimaryContainer: AppColors.onMintSageDark,
      secondary: AppColors.oliveLeafDark,
      onSecondary: AppColors.onMintLeafDark,
      tertiary: AppColors.warmApricotDark,
      onTertiary: AppColors.onWarmApricotDark,
      error: AppColors.dangerDark,
      onError: Color(0xFF2B0E0E),
      surface: AppColors.deepForestDark,
      onSurface: AppColors.creamInkDark,
      surfaceContainerLowest: AppColors.forestCardDark,
      surfaceContainerLow: AppColors.forestRecessedDark,
      surfaceContainerHigh: AppColors.forestTrackDark,
      onSurfaceVariant: AppColors.sageInkDark,
      outline: AppColors.subtleBorderDark,
      outlineVariant: AppColors.subtleBorderDark,
    ),
    semantics: PouchySemanticColors.dark,
  );

  static TextTheme _buildTextTheme(ColorScheme scheme) {
    final cabinBase = GoogleFonts.cabinTextTheme();
    final openSansBase = GoogleFonts.openSansTextTheme();

    return TextTheme(
      displaySmall: cabinBase.displaySmall?.copyWith(
        fontSize: 34,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: scheme.onSurface,
      ),
      headlineLarge: cabinBase.headlineLarge?.copyWith(
        fontSize: 30,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: scheme.onSurface,
      ),
      headlineMedium: cabinBase.headlineMedium?.copyWith(
        fontSize: 24,
        height: 1.32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: scheme.onSurface,
      ),
      titleLarge: cabinBase.titleLarge?.copyWith(
        fontSize: 20,
        height: 1.38,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleMedium: cabinBase.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleSmall: cabinBase.titleSmall?.copyWith(
        fontSize: 14,
        height: 1.42,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      bodyLarge: openSansBase.bodyLarge?.copyWith(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface,
      ),
      bodyMedium: openSansBase.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface,
      ),
      bodySmall: openSansBase.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.48,
        fontWeight: FontWeight.w400,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: openSansBase.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      labelMedium: openSansBase.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: openSansBase.labelSmall?.copyWith(
        fontSize: 11,
        height: 1.42,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required PouchySemanticColors semantics,
  }) {
    final textTheme = _buildTextTheme(colorScheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(alpha: 0.55),
        thickness: 1,
        space: 1,
      ),
      // Tonal cards with soft warm elevation and zero harsh 1px gray borders.
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: brightness == Brightness.light ? 2 : 0,
        shadowColor: semantics.cardShadow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: const StadiumBorder(),
          side: BorderSide(color: colorScheme.primary, width: 1.5),
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      extensions: [semantics],
    );
  }
}
