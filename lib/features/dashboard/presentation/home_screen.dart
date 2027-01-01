import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/icon_registry.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/pouchy_avatar.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/presentation/transactions_history_screen.dart';
import '../../wallets/presentation/jar_quick_deposit_sheet.dart';
import '../domain/daily_safe_to_spend.dart';

/// Warm Organic Paper-Craft Home Dashboard showing rolling Daily Safe-to-Spend,
/// 2-column 1-Tap Presets with live today counter, Warm Apricot Savings Jar
/// cards, and compact recent ledger.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final onboardingAsync = ref.watch(onboardingCompletedProvider);

    return onboardingAsync.when(
      loading: () => const PouchyLoadingView(),
      error: (err, _) => PouchyErrorView(
        message: err.toString(),
        onRetry: () => ref.invalidate(onboardingCompletedProvider),
      ),
      data: (completed) {
        if (!completed) return _OnboardingPromptCard(l10n: l10n);
        return _DashboardBody(l10n: l10n);
      },
    );
  }
}

class _OnboardingPromptCard extends StatelessWidget {
  const _OnboardingPromptCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Card(
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PouchyAvatar(size: 72, breathe: true),
              const SizedBox(height: 14),
              Text(
                l10n.homeSetupCtaTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.homeSetupCtaSubtitle,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              PouchyPrimaryButton(
                label: l10n.homeSetupCtaButton,
                onPressed: () => context.go('/onboarding'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dashboardSnapshotProvider);
    final presetsAsync = ref.watch(quickPresetsProvider);
    final recentAsync = ref.watch(recentTransactionsProvider);
    final recentTxs = recentAsync.valueOrNull ?? const <Transaction>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        snapshotAsync.when(
          loading: () => const SizedBox(
            height: 176,
            child: Card(child: PouchyLoadingView()),
          ),
          error: (e, _) => PouchyErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(dashboardSnapshotProvider),
          ),
          data: (snapshot) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PouchyStaggeredReveal(
                index: 0,
                child: RepaintBoundary(
                  child: _HeroDailyCard(l10n: l10n, snapshot: snapshot),
                ),
              ),
              if (snapshot != null && snapshot.jars.isNotEmpty) ...[
                const SizedBox(height: 20),
                PouchyStaggeredReveal(
                  index: 1,
                  child: _JarsOverviewSection(l10n: l10n, jars: snapshot.jars),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        presetsAsync.maybeWhen(
          data: (presets) => presets.isEmpty
              ? const SizedBox.shrink()
              : PouchyStaggeredReveal(
                  index: 2,
                  child: _QuickPresetsGrid(
                    l10n: l10n,
                    presets: presets,
                    recentTxs: recentTxs,
                  ),
                ),
          orElse: () => const SizedBox.shrink(),
        ),
        const SizedBox(height: 20),
        SectionHeader(
          title: l10n.homeRecentTransactionsTitle,
          action: TextButton(
            onPressed: () => context.push('/history'),
            child: Text(l10n.viewAllAction),
          ),
        ),
        const SizedBox(height: 4),
        recentAsync.when(
          loading: () => const PouchyLoadingView(),
          error: (e, _) => PouchyErrorView(message: e.toString()),
          data: (txs) {
            if (txs.isEmpty) {
              return EmptyStateView(
                icon: Icons.receipt_long_outlined,
                message: l10n.homeNoTransactions,
                useMascot: true,
              );
            }
            return Column(
              children: [
                for (var i = 0; i < txs.take(8).length; i++)
                  PouchyStaggeredReveal(
                    index: i,
                    child: _TransactionTile(tx: txs[i], l10n: l10n),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HeroDailyCard extends StatelessWidget {
  const _HeroDailyCard({required this.l10n, required this.snapshot});

  final AppLocalizations l10n;
  final DashboardSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final result = snapshot?.result;
    final displayAmount = result == null || result.safeToSpendToday < 0
        ? 0
        : result.safeToSpendToday;

    final statusNote = switch (result?.status) {
      BudgetHealthStatus.overToday => l10n.homeOverToday(
        MoneyFormat.formatVnd(result!.overspendAmount),
      ),
      BudgetHealthStatus.projectedOverCycle => l10n.homeProjectedOverCycle(
        MoneyFormat.formatVnd(result!.overspendAmount),
      ),
      BudgetHealthStatus.overCycle => l10n.homeOverCycle(
        MoneyFormat.formatVnd(result!.overspendAmount),
      ),
      _ =>
        snapshot == null
            ? null
            : l10n.homeRemainingDays(snapshot!.remainingDays),
    };

    final isWarning =
        result != null && result.status != BudgetHealthStatus.normal;
    final cardColor = isWarning
        ? semantics.dangerContainer
        : semantics.mintPanel;
    final fgColor = isWarning ? semantics.danger : semantics.onMintPanel;

    final cycleBudget = snapshot?.cycleBudget ?? 0;
    final cycleSpent = snapshot?.cycleSpent ?? 0;
    final cycleProgress = cycleBudget > 0
        ? (cycleSpent / cycleBudget).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: theme.brightness == Brightness.light
            ? [
                BoxShadow(
                  color: semantics.cardShadow,
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.safeToSpendToday,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: fgColor.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 6),
                      PouchyRollingAmount(
                        displayAmount,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: fgColor,
                        ),
                      ),
                      if (statusNote != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLowest
                                .withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            statusNote,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: fgColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const PouchyAvatar(size: 62),
              ],
            ),
            if (cycleBudget > 0) ...[
              const SizedBox(height: 16),
              PouchyAnimatedProgressBar(
                value: cycleProgress,
                minHeight: 6,
                backgroundColor: fgColor.withValues(alpha: 0.16),
                color: isWarning ? semantics.danger : theme.colorScheme.primary,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.homeCycleProgress(
                  MoneyFormat.formatVnd(cycleSpent),
                  MoneyFormat.formatVnd(cycleBudget),
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fgColor.withValues(alpha: 0.85),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _JarsOverviewSection extends StatelessWidget {
  const _JarsOverviewSection({required this.l10n, required this.jars});

  final AppLocalizations l10n;
  final List<JarProgressItem> jars;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.homeJarsProgressTitle,
          action: TextButton(
            onPressed: () => context.go('/wallets'),
            child: Text(l10n.viewAllAction),
          ),
        ),
        const SizedBox(height: 4),
        for (final item in jars.take(2))
          Hero(
            tag: 'jar_${item.jar.id}',
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: semantics.apricotPanel,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: theme.brightness == Brightness.light
                      ? [
                          BoxShadow(
                            color: semantics.cardShadow,
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLowest
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            IconRegistry.forKey(item.jar.iconKey),
                            color: semantics.onApricotPanel,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.jar.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: semantics.onApricotPanel,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                l10n.jarProgressTarget(
                                  MoneyFormat.formatVnd(item.jar.targetAmount),
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: semantics.onApricotPanel.withValues(
                                    alpha: 0.8,
                                  ),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        PouchyPressable(
                          pressedScale: 0.94,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () {
                              unawaited(HapticFeedback.lightImpact());
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) =>
                                    JarQuickDepositSheet(jar: item.jar),
                              );
                            },
                            child: Text(l10n.homeJarQuickDeposit),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PouchyAnimatedProgressBar(
                            value: item.jar.targetAmount > 0
                                ? item.currentAmount / item.jar.targetAmount
                                : 0.0,
                            minHeight: 7,
                            color: theme.colorScheme.primary,
                            backgroundColor: semantics.onApricotPanel
                                .withValues(alpha: 0.16),
                          ),
                        ),
                        const SizedBox(width: 10),
                        AmountText(
                          item.currentAmount,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: semantics.onApricotPanel,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 2-column compact grid of 1-Tap Habit Presets with bottom-right circular `+`
/// button that morphs into a `- N +` counter badge when tapped today.
class _QuickPresetsGrid extends ConsumerWidget {
  const _QuickPresetsGrid({
    required this.l10n,
    required this.presets,
    required this.recentTxs,
  });

  final AppLocalizations l10n;
  final List<QuickPreset> presets;
  final List<Transaction> recentTxs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = LocalDate.fromDateTime(DateTime.now());

    // Group today's preset transactions by label to power live `- N +` counters.
    final todayByLabel = <String, List<Transaction>>{};
    for (final tx in recentTxs) {
      if (tx.inputSource != 'preset') continue;
      final txDate = LocalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(
          tx.occurredAt,
          isUtc: true,
        ).toLocal(),
      );
      if (txDate == today) {
        (todayByLabel[tx.note] ??= []).add(tx);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.homeQuickPresetsTitle),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final preset in presets)
                  SizedBox(
                    width: cardWidth,
                    child: _PresetTileCard(
                      preset: preset,
                      todayMatches: todayByLabel[preset.label] ?? const [],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PresetTileCard extends ConsumerWidget {
  const _PresetTileCard({required this.preset, required this.todayMatches});

  final QuickPreset preset;
  final List<Transaction> todayMatches;

  Future<void> _increment(WidgetRef ref) async {
    unawaited(HapticFeedback.lightImpact());
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await ref
        .read(transactionRepositoryProvider)
        .logFromPreset(
          id: 'tx_${now}_${preset.id}',
          preset: preset,
          occurredAtMs: now,
          nowEpochMs: now,
        );
  }

  Future<void> _decrement(WidgetRef ref) async {
    if (todayMatches.isEmpty) return;
    unawaited(HapticFeedback.lightImpact());
    await ref
        .read(transactionRepositoryProvider)
        .softDelete(todayMatches.first.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final count = todayMatches.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: semantics.mintPanel.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    IconRegistry.forKey(preset.iconKey),
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    preset.label,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    MoneyFormat.formatVnd(preset.amount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                AnimatedSwitcher(
                  duration: PouchyMotion.resolve(context, PouchyMotion.fast),
                  switchInCurve: PouchyMotion.easeOut,
                  switchOutCurve: PouchyMotion.easeOut,
                  child: count == 0
                      ? PouchyPressable(
                          key: const ValueKey('add_only'),
                          pressedScale: 0.9,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _increment(ref),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: semantics.fabOlive,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                size: 20,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          key: const ValueKey('counter_badge'),
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _decrement(ref),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.remove_rounded,
                                    size: 15,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Text(
                                  '$count',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _increment(ref),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 15,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({required this.tx, required this.l10n});

  final Transaction tx;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final isExpense = tx.type == 'expense';
    final isIncome = tx.type == 'income';
    final signedAmount = isExpense ? -tx.amount : tx.amount;

    final amountColor = isExpense
        ? semantics.danger
        : isIncome
        ? semantics.income
        : theme.colorScheme.primary;

    final fallbackTitle = switch (tx.type) {
      'expense' => l10n.txTypeExpense,
      'income' => l10n.txTypeIncome,
      'transfer' => l10n.txTypeTransfer,
      'jar_deposit' => l10n.txTypeJarDeposit,
      'jar_withdraw' => l10n.txTypeJarWithdraw,
      _ => tx.type,
    };

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(Icons.delete_outline, color: theme.colorScheme.onError),
      ),
      onDismissed: (_) async {
        final repo = ref.read(transactionRepositoryProvider);
        await repo.softDelete(tx.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 5),
            content: Text(l10n.transactionDeleted),
            action: SnackBarAction(
              label: l10n.undoAction,
              onPressed: () => repo.restore(tx.id),
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => EditTransactionSheet(tx: tx),
          ),
          leading: SizedBox(
            width: 40,
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: amountColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isExpense
                    ? Icons.arrow_upward_rounded
                    : isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.swap_horiz_rounded,
                color: amountColor,
                size: 20,
              ),
            ),
          ),
          title: Text(
            tx.note.isEmpty ? fallbackTitle : tx.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          trailing: AmountText(
            signedAmount,
            style: theme.textTheme.titleSmall?.copyWith(color: amountColor),
          ),
        ),
      ),
    );
  }
}
