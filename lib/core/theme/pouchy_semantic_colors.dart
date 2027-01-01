import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic financial and status colors exposed via `Theme.of(context)`.
///
/// Keeps widgets decoupled from hardcoded hex values and brightness branches.
@immutable
final class PouchySemanticColors extends ThemeExtension<PouchySemanticColors> {
  const PouchySemanticColors({
    required this.needs,
    required this.needsContainer,
    required this.wants,
    required this.wantsContainer,
    required this.savings,
    required this.savingsContainer,
    required this.income,
    required this.incomeContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.heroNormalStart,
    required this.heroNormalEnd,
    required this.heroWarningStart,
    required this.heroWarningEnd,
    required this.heroBadgeText,
  });

  final Color needs;
  final Color needsContainer;
  final Color wants;
  final Color wantsContainer;
  final Color savings;
  final Color savingsContainer;
  final Color income;
  final Color incomeContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color heroNormalStart;
  final Color heroNormalEnd;
  final Color heroWarningStart;
  final Color heroWarningEnd;
  final Color heroBadgeText;

  static const light = PouchySemanticColors(
    needs: AppColors.bucketNeedsLight,
    needsContainer: AppColors.bucketNeedsContainerLight,
    wants: AppColors.bucketWantsLight,
    wantsContainer: AppColors.bucketWantsContainerLight,
    savings: AppColors.bucketSavingsLight,
    savingsContainer: AppColors.bucketSavingsContainerLight,
    income: AppColors.sproutGreenLight,
    incomeContainer: AppColors.sproutGreenContainerLight,
    warning: AppColors.warningAmberLight,
    warningContainer: AppColors.warningAmberContainerLight,
    danger: AppColors.dangerCoralLight,
    dangerContainer: AppColors.dangerCoralContainerLight,
    heroNormalStart: AppColors.heroNormalStartLight,
    heroNormalEnd: AppColors.heroNormalEndLight,
    heroWarningStart: AppColors.heroWarningStartLight,
    heroWarningEnd: AppColors.heroWarningEndLight,
    heroBadgeText: AppColors.accentGoldLight,
  );

  static const dark = PouchySemanticColors(
    needs: AppColors.bucketNeedsDark,
    needsContainer: AppColors.bucketNeedsContainerDark,
    wants: AppColors.bucketWantsDark,
    wantsContainer: AppColors.bucketWantsContainerDark,
    savings: AppColors.bucketSavingsDark,
    savingsContainer: AppColors.bucketSavingsContainerDark,
    income: AppColors.sproutGreenDark,
    incomeContainer: AppColors.sproutGreenContainerDark,
    warning: AppColors.warningAmberDark,
    warningContainer: AppColors.warningAmberContainerDark,
    danger: AppColors.dangerCoralDark,
    dangerContainer: AppColors.dangerCoralContainerDark,
    heroNormalStart: AppColors.heroNormalStartDark,
    heroNormalEnd: AppColors.heroNormalEndDark,
    heroWarningStart: AppColors.heroWarningStartDark,
    heroWarningEnd: AppColors.heroWarningEndDark,
    heroBadgeText: AppColors.accentGoldDark,
  );

  /// Safely resolves semantic colors from [context], falling back to the
  /// matching brightness palette if a widget test uses a plain `ThemeData`.
  static PouchySemanticColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PouchySemanticColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  PouchySemanticColors copyWith({
    Color? needs,
    Color? needsContainer,
    Color? wants,
    Color? wantsContainer,
    Color? savings,
    Color? savingsContainer,
    Color? income,
    Color? incomeContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? heroNormalStart,
    Color? heroNormalEnd,
    Color? heroWarningStart,
    Color? heroWarningEnd,
    Color? heroBadgeText,
  }) {
    return PouchySemanticColors(
      needs: needs ?? this.needs,
      needsContainer: needsContainer ?? this.needsContainer,
      wants: wants ?? this.wants,
      wantsContainer: wantsContainer ?? this.wantsContainer,
      savings: savings ?? this.savings,
      savingsContainer: savingsContainer ?? this.savingsContainer,
      income: income ?? this.income,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      heroNormalStart: heroNormalStart ?? this.heroNormalStart,
      heroNormalEnd: heroNormalEnd ?? this.heroNormalEnd,
      heroWarningStart: heroWarningStart ?? this.heroWarningStart,
      heroWarningEnd: heroWarningEnd ?? this.heroWarningEnd,
      heroBadgeText: heroBadgeText ?? this.heroBadgeText,
    );
  }

  @override
  PouchySemanticColors lerp(
    covariant ThemeExtension<PouchySemanticColors>? other,
    double t,
  ) {
    if (other is! PouchySemanticColors) return this;
    return PouchySemanticColors(
      needs: Color.lerp(needs, other.needs, t)!,
      needsContainer: Color.lerp(needsContainer, other.needsContainer, t)!,
      wants: Color.lerp(wants, other.wants, t)!,
      wantsContainer: Color.lerp(wantsContainer, other.wantsContainer, t)!,
      savings: Color.lerp(savings, other.savings, t)!,
      savingsContainer: Color.lerp(
        savingsContainer,
        other.savingsContainer,
        t,
      )!,
      income: Color.lerp(income, other.income, t)!,
      incomeContainer: Color.lerp(incomeContainer, other.incomeContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      heroNormalStart: Color.lerp(heroNormalStart, other.heroNormalStart, t)!,
      heroNormalEnd: Color.lerp(heroNormalEnd, other.heroNormalEnd, t)!,
      heroWarningStart: Color.lerp(
        heroWarningStart,
        other.heroWarningStart,
        t,
      )!,
      heroWarningEnd: Color.lerp(heroWarningEnd, other.heroWarningEnd, t)!,
      heroBadgeText: Color.lerp(heroBadgeText, other.heroBadgeText, t)!,
    );
  }
}
