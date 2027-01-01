import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/icon_registry.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../subscriptions/presentation/add_subscription_sheet.dart';
import 'jar_quick_deposit_sheet.dart';
import 'wallet_checkin_sheet.dart';

/// Warm Organic Paper-Craft Wallets & Jars screen.
///
/// Highlights Total Available Balance at top, shows 1 crisp balance per wallet
/// (tap to inspect Real / In Jars / Available in a detail sheet), and presents
/// Savings Jars on Warm Apricot cards with quick `+ Top up`.
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  void _openWalletDetailSheet(
    BuildContext context, {
    required Wallet wallet,
    required WalletBalance? balance,
    required AppLocalizations l10n,
  }) {
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: semantics.mintPanel.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        IconRegistry.forKey(wallet.iconKey),
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(wallet.name, style: theme.textTheme.titleLarge),
                          Text(
                            l10n.walletDetailSubtitle,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _DetailBalanceRow(
                  label: l10n.walletRealBalance,
                  amount: balance?.realBalance ?? 0,
                ),
                const SizedBox(height: 10),
                _DetailBalanceRow(
                  label: l10n.walletReservedBalance,
                  amount: balance?.reservedInJars ?? 0,
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                _DetailBalanceRow(
                  label: l10n.walletAvailableBalance,
                  amount: balance?.availableBalance ?? 0,
                  emphasize: true,
                ),
                const SizedBox(height: 18),
                PouchyPrimaryButton(
                  label: l10n.walletCheckinAction,
                  icon: Icons.fact_check_outlined,
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    Navigator.pop(ctx);
                    final saved = await showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => WalletCheckinSheet(wallet: wallet),
                    );
                    if (saved == true) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.walletCheckinSaved)),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final walletsAsync = ref.watch(activeWalletsProvider);
    final jarsAsync = ref.watch(activeJarsProvider);
    final subs = ref.watch(activeSubscriptionsProvider).valueOrNull ?? const [];
    final pendingOccurrences =
        ref.watch(pendingSubscriptionOccurrencesProvider).valueOrNull ??
        const [];
    final subById = {for (final s in subs) s.id: s};
    final walletBalances =
        ref.watch(walletBalancesProvider).valueOrNull ?? const [];
    final jarBalances = ref.watch(jarBalancesProvider).valueOrNull ?? const [];

    final balanceByWallet = {for (final b in walletBalances) b.walletId: b};
    final balanceByJar = {
      for (final b in jarBalances) b.jarId: b.currentAmount,
    };

    return walletsAsync.when(
      loading: () => const PouchyLoadingView(),
      error: (e, _) => PouchyErrorView(
        message: e.toString(),
        onRetry: () {
          ref.invalidate(activeWalletsProvider);
          ref.invalidate(activeJarsProvider);
        },
      ),
      data: (wallets) {
        final jars = jarsAsync.valueOrNull ?? const [];
        if (wallets.isEmpty && jars.isEmpty) {
          return Center(
            child: EmptyStateView(
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.walletsSectionTitle,
              message: l10n.homeSetupCtaSubtitle,
              useMascot: true,
            ),
          );
        }

        var totalAvailable = 0;
        for (final w in wallets) {
          if (w.includeInTotal == 1) {
            totalAvailable += balanceByWallet[w.id]?.availableBalance ?? 0;
          }
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            // Hero Total Available Balance
            PouchyStaggeredReveal(
              index: 0,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: semantics.mintPanel,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.walletsTotalAvailable,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: semantics.onMintPanel.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 6),
                    PouchyRollingAmount(
                      totalAvailable,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: semantics.onMintPanel,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            SectionHeader(title: l10n.walletsSectionTitle),
            const SizedBox(height: 6),
            for (var i = 0; i < wallets.length; i++)
              PouchyStaggeredReveal(
                index: i + 1,
                child: Card(
                  key: ValueKey(wallets[i].id),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    onTap: () => _openWalletDetailSheet(
                      context,
                      wallet: wallets[i],
                      balance: balanceByWallet[wallets[i].id],
                      l10n: l10n,
                    ),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: semantics.mintPanel.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        IconRegistry.forKey(wallets[i].iconKey),
                        color: theme.colorScheme.primary,
                        size: 21,
                      ),
                    ),
                    title: Text(
                      wallets[i].name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AmountText(
                          balanceByWallet[wallets[i].id]?.availableBalance ?? 0,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 16),
            SectionHeader(title: l10n.jarsSectionTitle),
            const SizedBox(height: 6),
            if (jarsAsync.isLoading)
              const PouchyLoadingView()
            else if (jars.isEmpty)
              EmptyStateView(
                icon: Icons.savings_outlined,
                message: l10n.homeSetupCtaSubtitle,
              )
            else
              for (var i = 0; i < jars.length; i++)
                Builder(
                  builder: (context) {
                    final jar = jars[i];
                    final current = balanceByJar[jar.id] ?? 0;
                    final progress = jar.targetAmount > 0
                        ? current / jar.targetAmount
                        : 0.0;
                    return PouchyStaggeredReveal(
                      index: i + 2,
                      child: Hero(
                        tag: 'jar_${jar.id}',
                        child: Material(
                          type: MaterialType.transparency,
                          child: Container(
                            key: ValueKey(jar.id),
                            margin: const EdgeInsets.only(bottom: 12),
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
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: theme
                                            .colorScheme
                                            .surfaceContainerLowest
                                            .withValues(alpha: 0.7),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        IconRegistry.forKey(jar.iconKey),
                                        color: semantics.onApricotPanel,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            jar.name,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  color:
                                                      semantics.onApricotPanel,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            l10n.jarProgressTarget(
                                              MoneyFormat.formatVnd(
                                                jar.targetAmount,
                                              ),
                                            ),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: semantics
                                                      .onApricotPanel
                                                      .withValues(alpha: 0.8),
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
                                          unawaited(
                                            HapticFeedback.lightImpact(),
                                          );
                                          showModalBottomSheet<void>(
                                            context: context,
                                            isScrollControlled: true,
                                            builder: (_) =>
                                                JarQuickDepositSheet(jar: jar),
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
                                        value: progress,
                                        minHeight: 7,
                                        color: theme.colorScheme.primary,
                                        backgroundColor: semantics
                                            .onApricotPanel
                                            .withValues(alpha: 0.16),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    AmountText(
                                      current,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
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
                    );
                  },
                ),

            const SizedBox(height: 16),
            SectionHeader(
              title: l10n.subscriptionsSectionTitle,
              action: wallets.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final saved = await showModalBottomSheet<bool>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) =>
                              AddSubscriptionSheet(wallets: wallets),
                        );
                        if (saved == true) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.subscriptionsSaved)),
                          );
                        }
                      },
                      child: Text(l10n.subscriptionsAddAction),
                    ),
            ),
            const SizedBox(height: 6),
            if (subs.isEmpty)
              EmptyStateView(
                icon: Icons.autorenew_rounded,
                message: l10n.subscriptionsEmpty,
              )
            else ...[
              for (final occ in pendingOccurrences)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                subById[occ.subscriptionId]?.name ??
                                    occ.subscriptionId,
                                style: theme.textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            AmountText(
                              occ.expectedAmount,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(occ.dueDate, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () async {
                                await ref
                                    .read(subscriptionRepositoryProvider)
                                    .skipOccurrence(occ.id);
                                ref.invalidate(
                                  pendingSubscriptionOccurrencesProvider,
                                );
                                ref.invalidate(dashboardSnapshotProvider);
                              },
                              child: Text(l10n.subscriptionsSkipAction),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () async {
                                await ref
                                    .read(subscriptionRepositoryProvider)
                                    .confirmOccurrence(occurrenceId: occ.id);
                                ref.invalidate(
                                  pendingSubscriptionOccurrencesProvider,
                                );
                                ref.invalidate(dashboardSnapshotProvider);
                                ref.invalidate(walletBalancesProvider);
                                ref.invalidate(recentTransactionsProvider);
                                ref.invalidate(allTransactionsProvider);
                              },
                              child: Text(l10n.subscriptionsConfirmAction),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              for (final sub in subs)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      Icons.autorenew_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      sub.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      l10n.onboardingCycleDayMonthly(sub.billingDay ?? 1),
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: AmountText(
                      sub.currentAmount,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _DetailBalanceRow extends StatelessWidget {
  const _DetailBalanceRow({
    required this.label,
    required this.amount,
    this.emphasize = false,
  });

  final String label;
  final int amount;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: emphasize
                ? theme.textTheme.titleMedium
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
        ),
        const SizedBox(width: 8),
        AmountText(
          amount,
          style: emphasize
              ? theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                )
              : theme.textTheme.titleSmall,
        ),
      ],
    );
  }
}
