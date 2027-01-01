import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/paper_grain_overlay.dart';
import '../../../core/widgets/pouchy_avatar.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/pouchy_selection_card.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/starter_template.dart';

/// 2-step Warm Organic Paper-Craft account-free onboarding flow.
///
/// Step 1: Organic curved welcome split with breathing Pouchy mascot.
/// Step 2: Starter persona cards, large `Cabin` VND input, and cycle day pills.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  PersonaTemplate _selected = PersonaTemplate.office;
  final _amountController = TextEditingController(text: '10.000.000');
  int _cycleDay = 1;
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _setAmount(int amount) {
    unawaited(HapticFeedback.selectionClick());
    final formatted = MoneyFormat.formatVnd(amount).replaceAll(' đ', '');
    _amountController.text = formatted;
    setState(() {});
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;

    final rawAmount = VndInputFormatter.parseDigits(_amountController.text);
    final cycleBudget = _selected == PersonaTemplate.office
        ? BudgetSplit503020.fromIncome(rawAmount).spendingBudget
        : rawAmount;

    setState(() => _submitting = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      await ref
          .read(onboardingRepositoryProvider)
          .completeOnboarding(
            template: _selected,
            cycleBudget: cycleBudget,
            cycleStartDay: _cycleDay,
            today: LocalDate.fromDateTime(DateTime.now()),
          );
      ref.invalidate(onboardingCompletedProvider);
      ref.invalidate(dashboardSnapshotProvider);
      if (mounted) context.go('/home');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _openCustomDayBottomSheet(BuildContext context, AppLocalizations l10n) {
    var tempDay = _cycleDay;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.onboardingCycleDaySheetTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: tempDay.toDouble(),
                      min: 1,
                      max: 31,
                      divisions: 30,
                      label: l10n.onboardingCycleDayPicked(tempDay),
                      onChanged: (val) =>
                          setModalState(() => tempDay = val.round()),
                    ),
                    Center(
                      child: Text(
                        l10n.onboardingCycleDayMonthly(tempDay),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PouchyPrimaryButton(
                      label: l10n.confirmAction,
                      onPressed: () {
                        setState(() => _cycleDay = tempDay);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final duration = PouchyMotion.resolve(context, PouchyMotion.morph);

    return Scaffold(
      body: PaperGrainOverlay(
        child: AnimatedSwitcher(
          duration: duration,
          switchInCurve: PouchyMotion.easeOut,
          switchOutCurve: PouchyMotion.easeOut,
          child: _step == 0
              ? _WelcomeStep(
                  key: const ValueKey('onboarding_step_0'),
                  l10n: l10n,
                  canPop: context.canPop(),
                  onBack: () => context.pop(),
                  onNext: () {
                    unawaited(HapticFeedback.lightImpact());
                    setState(() => _step = 1);
                  },
                )
              : _SetupStep(
                  key: const ValueKey('onboarding_step_1'),
                  l10n: l10n,
                  formKey: _formKey,
                  selected: _selected,
                  amountController: _amountController,
                  cycleDay: _cycleDay,
                  submitting: _submitting,
                  onBack: () => setState(() => _step = 0),
                  onSelectPersona: (p) {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _selected = p);
                  },
                  onAmountChanged: () => setState(() {}),
                  onQuickAmount: _setAmount,
                  onSelectDay: (d) => setState(() => _cycleDay = d),
                  onCustomDay: () => _openCustomDayBottomSheet(context, l10n),
                  onSubmit: _submit,
                ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({
    super.key,
    required this.l10n,
    required this.canPop,
    required this.onBack,
    required this.onNext,
  });

  final AppLocalizations l10n;
  final bool canPop;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);

    return Column(
      children: [
        Expanded(
          flex: 6,
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                if (canPop)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PouchyAvatar(
                          size: 132,
                          showGlow: true,
                          breathe: true,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.onboardingTitle,
                          style: theme.textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.splashTagline,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ClipPath(
          clipper: _OrganicTopWaveClipper(),
          child: Container(
            width: double.infinity,
            color: semantics.mintPanel,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 52, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.homeSetupCtaSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: semantics.onMintPanel,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    PouchyPrimaryButton(
                      label: l10n.onboardingGetStarted,
                      onPressed: onNext,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 15,
                          color: semantics.onMintPanel.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.onboardingPrivacyCompact,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantics.onMintPanel.withValues(
                                alpha: 0.85,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrganicTopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 32)
      ..quadraticBezierTo(size.width * 0.28, -8, size.width * 0.56, 18)
      ..quadraticBezierTo(size.width * 0.82, 42, size.width, 14)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _SetupStep extends StatelessWidget {
  const _SetupStep({
    super.key,
    required this.l10n,
    required this.formKey,
    required this.selected,
    required this.amountController,
    required this.cycleDay,
    required this.submitting,
    required this.onBack,
    required this.onSelectPersona,
    required this.onAmountChanged,
    required this.onQuickAmount,
    required this.onSelectDay,
    required this.onCustomDay,
    required this.onSubmit,
  });

  final AppLocalizations l10n;
  final GlobalKey<FormState> formKey;
  final PersonaTemplate selected;
  final TextEditingController amountController;
  final int cycleDay;
  final bool submitting;
  final VoidCallback onBack;
  final ValueChanged<PersonaTemplate> onSelectPersona;
  final VoidCallback onAmountChanged;
  final ValueChanged<int> onQuickAmount;
  final ValueChanged<int> onSelectDay;
  final VoidCallback onCustomDay;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsedIncome = VndInputFormatter.parseDigits(amountController.text);
    final split = BudgetSplit503020.fromIncome(parsedIncome);
    final isCustomDay = cycleDay != 1 && cycleDay != 5 && cycleDay != 15;

    return SafeArea(
      child: Form(
        key: formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: Text(
                      l10n.onboardingSelectPersona,
                      style: theme.textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  for (var i = 0; i < PersonaTemplate.values.length; i++)
                    PouchyStaggeredReveal(
                      index: i,
                      child: _PersonaOptionCard(
                        persona: PersonaTemplate.values[i],
                        selected: selected == PersonaTemplate.values[i],
                        onTap: () => onSelectPersona(PersonaTemplate.values[i]),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    selected == PersonaTemplate.office
                        ? l10n.onboardingIncomeLabel
                        : l10n.onboardingBudgetLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  VndCurrencyField(
                    controller: amountController,
                    hintText: '10.000.000',
                    onChanged: (_) => onAmountChanged(),
                    validator: (value) {
                      final parsed = VndInputFormatter.parseDigits(value ?? '');
                      if (parsed <= 0) return l10n.validationInvalidAmount;
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  QuickActionChips(
                    items: [
                      (
                        label: l10n.amountMillionShort(5),
                        onPressed: () => onQuickAmount(5000000),
                      ),
                      (
                        label: l10n.amountMillionShort(10),
                        onPressed: () => onQuickAmount(10000000),
                      ),
                      (
                        label: l10n.amountMillionShort(15),
                        onPressed: () => onQuickAmount(15000000),
                      ),
                      (
                        label: l10n.amountMillionShort(20),
                        onPressed: () => onQuickAmount(20000000),
                      ),
                    ],
                  ),
                  if (selected == PersonaTemplate.office) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.onboardingSplitPreview(
                              MoneyFormat.formatVnd(split.spendingBudget),
                            ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.onboardingSplitDetail(
                              MoneyFormat.formatVnd(split.needs),
                              MoneyFormat.formatVnd(split.wants),
                              MoneyFormat.formatVnd(split.savings),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    l10n.onboardingCycleDayLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          l10n.onboardingCycleDay1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: cycleDay == 1,
                        onSelected: (_) => onSelectDay(1),
                      ),
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          l10n.onboardingCycleDay5,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: cycleDay == 5,
                        onSelected: (_) => onSelectDay(5),
                      ),
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          l10n.onboardingCycleDay15,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: cycleDay == 15,
                        onSelected: (_) => onSelectDay(15),
                      ),
                      ActionChip(
                        avatar: const Icon(
                          Icons.edit_calendar_outlined,
                          size: 16,
                        ),
                        label: Text(
                          isCustomDay
                              ? l10n.onboardingCycleDayPicked(cycleDay)
                              : l10n.onboardingCycleDayCustom,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: onCustomDay,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              color: theme.colorScheme.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PouchyPrimaryButton(
                    label: l10n.onboardingStartButton,
                    onPressed: submitting ? null : onSubmit,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          l10n.onboardingPrivacyCompact,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonaOptionCard extends StatelessWidget {
  const _PersonaOptionCard({
    required this.persona,
    required this.selected,
    required this.onTap,
  });

  final PersonaTemplate persona;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);

    final (
      title,
      subtitle,
      icon,
      needsRatio,
      wantsRatio,
      savingsRatio,
    ) = switch (persona) {
      PersonaTemplate.student => (
        l10n.personaStudentTitle,
        l10n.personaStudentSubtitle,
        Icons.school_outlined,
        60,
        30,
        10,
      ),
      PersonaTemplate.office => (
        l10n.personaOfficeTitle,
        l10n.personaOfficeSubtitle,
        Icons.work_outline,
        50,
        30,
        20,
      ),
      PersonaTemplate.freelancer => (
        l10n.personaFreelancerTitle,
        l10n.personaFreelancerSubtitle,
        Icons.laptop_mac_outlined,
        40,
        40,
        20,
      ),
    };

    return PouchySelectionCard(
      selected: selected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: PouchyMotion.resolve(context, PouchyMotion.standard),
                curve: PouchyMotion.easeOut,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerLow,
                  // Concentric radius: outer 24dp - padding 14dp = 10dp.
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: selected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(
                    flex: needsRatio,
                    child: Container(color: semantics.needs),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: wantsRatio,
                    child: Container(color: semantics.wants),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: savingsRatio,
                    child: Container(color: semantics.savings),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
