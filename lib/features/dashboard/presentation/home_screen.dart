import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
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
import '../domain/daily_safe_to_spend.dart';

/// Home Dashboard showing Daily Safe-to-Spend, cycle progress, 1-Tap Presets,
/// savings jar progress, and recent ledger entries.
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
        if (!completed) {
          return _OnboardingPromptCard(l10n: l10n);
        }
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
              Icon(
                Icons.savings_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        snapshotAsync.when(
          loading: () => const SizedBox(
            height: 168,
            child: Card(child: PouchyLoadingView()),
          ),
          error: (e, _) => PouchyErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(dashboardSnapshotProvider),
          ),
          data: (snapshot) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RepaintBoundary(
                child: _HeroDailyCard(l10n: l10n, snapshot: snapshot),
              ),
              if (snapshot != null && snapshot.jars.isNotEmpty) ...[
                const SizedBox(height: 20),
                _JarsOverviewSection(l10n: l10n, jars: snapshot.jars),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        presetsAsync.maybeWhen(
          data: (presets) => presets.isEmpty
              ? const SizedBox.shrink()
              : _QuickPresetsRow(l10n: l10n, presets: presets),
          orElse: () => const SizedBox.shrink(),
        ),
        const SizedBox(height: 16),
        SectionHeader(
          title: l10n.homeRecentTransactionsTitle,
          action: TextButton(
            onPressed: () => context.push('/history'),
            child: Text(l10n.viewAllAction),
          ),
        ),
        const SizedBox(height: 6),
        recentAsync.when(
          loading: () => const PouchyLoadingView(),
          error: (e, _) => PouchyErrorView(message: e.toString()),
          data: (txs) {
            if (txs.isEmpty) {
              return EmptyStateView(
                icon: Icons.receipt_long_outlined,
                message: l10n.homeNoTransactions,
              );
            }
            return Column(
              children: [
                for (final tx in txs.take(8))
                  _TransactionTile(tx: tx, l10n: l10n),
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
    final gradientColors = isWarning
        ? [semantics.heroWarningStart, semantics.heroWarningEnd]
        : [semantics.heroNormalStart, semantics.heroNormalEnd];

    final cycleBudget = snapshot?.cycleBudget ?? 0;
    final cycleSpent = snapshot?.cycleSpent ?? 0;
    final cycleProgress = cycleBudget > 0
        ? (cycleSpent / cycleBudget).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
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
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AmountText(
                        displayAmount,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      if (statusNote != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            statusNote,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isWarning
                                  ? Colors.white
                                  : semantics.heroBadgeText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const PouchyAvatar(size: 64),
              ],
            ),
            if (cycleBudget > 0) ...[
              const SizedBox(height: 16),
              PouchyAnimatedProgressBar(
                value: cycleProgress,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                color: isWarning ? Colors.white : semantics.heroBadgeText,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.homeCycleProgress(
                  MoneyFormat.formatVnd(cycleSpent),
                  MoneyFormat.formatVnd(cycleBudget),
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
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
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.jar.name,
                          style: theme.textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AmountText(
                        item.currentAmount,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: semantics.savings,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PouchyAnimatedProgressBar(
                    value: item.jar.targetAmount > 0
                        ? (item.currentAmount / item.jar.targetAmount)
                        : 0.0,
                    minHeight: 6,
                    color: semantics.savings,
                    backgroundColor: semantics.savingsContainer,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.jarProgressTarget(
                      MoneyFormat.formatVnd(item.jar.targetAmount),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickPresetsRow extends ConsumerWidget {
  const _QuickPresetsRow({required this.l10n, required this.presets});

  final AppLocalizations l10n;
  final List<QuickPreset> presets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.homeQuickPresetsTitle),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in presets)
              ActionChip(
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: Text(
                  '${preset.label} · ${MoneyFormat.formatVnd(preset.amount)}',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                onPressed: () async {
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
                },
              ),
          ],
        ),
      ],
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
          borderRadius: BorderRadius.circular(16),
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
                color: amountColor.withValues(alpha: 0.12),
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
