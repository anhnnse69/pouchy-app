import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';

/// Displays Virtual Wallets (Real / In Jars / Available per PRD H-03) and
/// active Savings Jars with full loading, error, empty, and populated states.
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final walletsAsync = ref.watch(activeWalletsProvider);
    final jarsAsync = ref.watch(activeJarsProvider);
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyStateView(
                icon: Icons.account_balance_wallet_outlined,
                title: l10n.walletsSectionTitle,
                message: l10n.homeSetupCtaSubtitle,
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            SectionHeader(title: l10n.walletsSectionTitle),
            const SizedBox(height: 6),
            for (final w in wallets)
              Card(
                key: ValueKey(w.id),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricColumn(
                              label: l10n.walletRealBalance,
                              amount: balanceByWallet[w.id]?.realBalance ?? 0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricColumn(
                              label: l10n.walletReservedBalance,
                              amount:
                                  balanceByWallet[w.id]?.reservedInJars ?? 0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MetricColumn(
                              label: l10n.walletAvailableBalance,
                              amount:
                                  balanceByWallet[w.id]?.availableBalance ?? 0,
                              emphasize: true,
                            ),
                          ),
                        ],
                      ),
                    ],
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
              for (final jar in jars)
                Builder(
                  builder: (context) {
                    final current = balanceByJar[jar.id] ?? 0;
                    final progress = jar.targetAmount > 0
                        ? (current / jar.targetAmount).clamp(0.0, 1.0)
                        : 0.0;
                    return Card(
                      key: ValueKey(jar.id),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    jar.name,
                                    style: theme.textTheme.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AmountText(
                                  current,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: semantics.savings,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            PouchyAnimatedProgressBar(
                              value: progress,
                              minHeight: 7,
                              color: semantics.savings,
                              backgroundColor: semantics.savingsContainer,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.jarProgressTarget(
                                MoneyFormat.formatVnd(jar.targetAmount),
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
                    );
                  },
                ),
          ],
        );
      },
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(height: 2),
        AmountText(
          amount,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            color: emphasize ? theme.colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}
