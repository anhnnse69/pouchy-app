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
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/pouchy_selection_card.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/starter_template.dart';

/// Account-free onboarding flow with 3 starter templates and local-storage
/// privacy disclosure (PRD Section 2, H-10, H-11).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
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
    final theme = Theme.of(context);
    final parsedIncome = VndInputFormatter.parseDigits(_amountController.text);
    final split = BudgetSplit503020.fromIncome(parsedIncome);
    final isCustomDay = _cycleDay != 1 && _cycleDay != 5 && _cycleDay != 15;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onboardingTitle),
        automaticallyImplyLeading: context.canPop(),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Card(
                      color: theme.colorScheme.primaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: theme.colorScheme.primary,
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.onboardingPrivacyNotice,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.onboardingSelectPersona,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    for (final persona in PersonaTemplate.values)
                      _PersonaOptionCard(
                        persona: persona,
                        selected: _selected == persona,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selected = persona);
                        },
                      ),
                    const SizedBox(height: 16),
                    Text(
                      _selected == PersonaTemplate.office
                          ? l10n.onboardingIncomeLabel
                          : l10n.onboardingBudgetLabel,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    VndCurrencyField(
                      controller: _amountController,
                      hintText: '10.000.000',
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        final parsed = VndInputFormatter.parseDigits(
                          value ?? '',
                        );
                        if (parsed <= 0) {
                          return l10n.validationInvalidAmount;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    QuickActionChips(
                      items: [
                        (
                          label: l10n.amountMillionShort(5),
                          onPressed: () => _setAmount(5000000),
                        ),
                        (
                          label: l10n.amountMillionShort(10),
                          onPressed: () => _setAmount(10000000),
                        ),
                        (
                          label: l10n.amountMillionShort(15),
                          onPressed: () => _setAmount(15000000),
                        ),
                        (
                          label: l10n.amountMillionShort(20),
                          onPressed: () => _setAmount(20000000),
                        ),
                      ],
                    ),
                    if (_selected == PersonaTemplate.office) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(height: 20),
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
                          label: Text(
                            l10n.onboardingCycleDay1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: _cycleDay == 1,
                          onSelected: (_) => setState(() => _cycleDay = 1),
                        ),
                        ChoiceChip(
                          label: Text(
                            l10n.onboardingCycleDay5,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: _cycleDay == 5,
                          onSelected: (_) => setState(() => _cycleDay = 5),
                        ),
                        ChoiceChip(
                          label: Text(
                            l10n.onboardingCycleDay15,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: _cycleDay == 15,
                          onSelected: (_) => setState(() => _cycleDay = 15),
                        ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.edit_calendar_outlined,
                            size: 16,
                          ),
                          label: Text(
                            isCustomDay
                                ? l10n.onboardingCycleDayPicked(_cycleDay)
                                : l10n.onboardingCycleDayCustom,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () =>
                              _openCustomDayBottomSheet(context, l10n),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: PouchyPrimaryButton(
                  label: l10n.onboardingStartButton,
                  onPressed: _submitting ? null : _submit,
                ),
              ),
            ],
          ),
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
                      : theme.colorScheme.primaryContainer,
                  // Concentric radius: outer 20dp - padding 12dp = 8dp.
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: selected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onPrimaryContainer,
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
