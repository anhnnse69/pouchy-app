import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic financial, organic surface, and morph-panel colors exposed via
/// `Theme.of(context)`.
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
    required this.mintPanel,
    required this.onMintPanel,
    required this.apricotPanel,
    required this.onApricotPanel,
    required this.slatePanel,
    required this.creamPanel,
    required this.fabOlive,
    required this.cardShadow,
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
  final Color mintPanel;
  final Color onMintPanel;
  final Color apricotPanel;
  final Color onApricotPanel;
  final Color slatePanel;
  final Color creamPanel;
  final Color fabOlive;
  final Color cardShadow;

  static const light = PouchySemanticColors(
    needs: AppColors.needsLight,
    needsContainer: AppColors.needsContainerLight,
    wants: AppColors.wantsLight,
    wantsContainer: AppColors.wantsContainerLight,
    savings: AppColors.savingsLight,
    savingsContainer: AppColors.savingsContainerLight,
    income: AppColors.incomeLight,
    incomeContainer: AppColors.incomeContainerLight,
    warning: AppColors.warningLight,
    warningContainer: AppColors.warningContainerLight,
    danger: AppColors.dangerLight,
    dangerContainer: AppColors.dangerContainerLight,
    mintPanel: AppColors.mintSageLight,
    onMintPanel: AppColors.onMintSageLight,
    apricotPanel: AppColors.warmApricotLight,
    onApricotPanel: AppColors.darkInkLight,
    slatePanel: AppColors.softSlateLight,
    creamPanel: AppColors.creamPaperDeepLight,
    fabOlive: AppColors.oliveLeafLight,
    cardShadow: Color(0x0D254043),
  );

  static const dark = PouchySemanticColors(
    needs: AppColors.needsDark,
    needsContainer: AppColors.needsContainerDark,
    wants: AppColors.wantsDark,
    wantsContainer: AppColors.wantsContainerDark,
    savings: AppColors.savingsDark,
    savingsContainer: AppColors.savingsContainerDark,
    income: AppColors.incomeDark,
    incomeContainer: AppColors.incomeContainerDark,
    warning: AppColors.warningDark,
    warningContainer: AppColors.warningContainerDark,
    danger: AppColors.dangerDark,
    dangerContainer: AppColors.dangerContainerDark,
    mintPanel: AppColors.mintSageDark,
    onMintPanel: AppColors.onMintSageDark,
    apricotPanel: AppColors.warmApricotDark,
    onApricotPanel: AppColors.onWarmApricotDark,
    slatePanel: AppColors.softSlateDark,
    creamPanel: AppColors.forestCardDark,
    fabOlive: AppColors.oliveLeafDark,
    cardShadow: Color(0x26051313),
  );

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
    Color? mintPanel,
    Color? onMintPanel,
    Color? apricotPanel,
    Color? onApricotPanel,
    Color? slatePanel,
    Color? creamPanel,
    Color? fabOlive,
    Color? cardShadow,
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
      mintPanel: mintPanel ?? this.mintPanel,
      onMintPanel: onMintPanel ?? this.onMintPanel,
      apricotPanel: apricotPanel ?? this.apricotPanel,
      onApricotPanel: onApricotPanel ?? this.onApricotPanel,
      slatePanel: slatePanel ?? this.slatePanel,
      creamPanel: creamPanel ?? this.creamPanel,
      fabOlive: fabOlive ?? this.fabOlive,
      cardShadow: cardShadow ?? this.cardShadow,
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
      mintPanel: Color.lerp(mintPanel, other.mintPanel, t)!,
      onMintPanel: Color.lerp(onMintPanel, other.onMintPanel, t)!,
      apricotPanel: Color.lerp(apricotPanel, other.apricotPanel, t)!,
      onApricotPanel: Color.lerp(onApricotPanel, other.onApricotPanel, t)!,
      slatePanel: Color.lerp(slatePanel, other.slatePanel, t)!,
      creamPanel: Color.lerp(creamPanel, other.creamPanel, t)!,
      fabOlive: Color.lerp(fabOlive, other.fabOlive, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}
