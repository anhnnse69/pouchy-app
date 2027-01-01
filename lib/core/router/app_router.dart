import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/transactions/presentation/quick_add_sheet.dart';
import '../../features/transactions/presentation/transactions_history_screen.dart';
import '../../features/wallets/presentation/wallets_screen.dart';
import '../../l10n/app_localizations.dart';
import '../providers/privacy_provider.dart';
import '../theme/pouchy_semantic_colors.dart';
import '../widgets/paper_grain_overlay.dart';
import '../widgets/pouchy_avatar.dart';
import '../widgets/pouchy_motion.dart';

/// Declarative GoRouter with startup splash, onboarding, history, and 4-tab
/// Warm Organic shell featuring a centered circular `+` action bar.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const TransactionHistoryScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _PouchyShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallets',
                builder: (context, state) => const WalletsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _PouchyShell extends StatelessWidget {
  const _PouchyShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _openQuickAdd(BuildContext context) {
    unawaited(HapticFeedback.lightImpact());
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuickAddSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const ExcludeSemantics(child: PouchyAvatar(size: 32)),
            const SizedBox(width: 10),
            Text(l10n.appName, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        actions: [_PrivacyToggleButton(tooltip: l10n.privacyToggleTooltip)],
      ),
      body: PaperGrainOverlay(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: navigationShell,
          ),
        ),
      ),
      bottomNavigationBar: _OrganicBottomBar(
        currentIndex: navigationShell.currentIndex,
        onSelectTab: (index) {
          unawaited(HapticFeedback.selectionClick());
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        onQuickAdd: () => _openQuickAdd(context),
      ),
    );
  }
}

/// Custom warm cream/forest bottom bar with a centered circular Olive Leaf `+`
/// button nestled inside a surface-matched cutout ring.
class _OrganicBottomBar extends StatelessWidget {
  const _OrganicBottomBar({
    required this.currentIndex,
    required this.onSelectTab,
    required this.onQuickAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = PouchySemanticColors.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: isLight
            ? [
                BoxShadow(
                  color: semantics.cardShadow,
                  blurRadius: 18,
                  offset: const Offset(0, -4),
                ),
              ]
            : null,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home_rounded,
                      label: l10n.navHome,
                      selected: currentIndex == 0,
                      onTap: () => onSelectTab(0),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.account_balance_wallet_outlined,
                      selectedIcon: Icons.account_balance_wallet_rounded,
                      label: l10n.navWallets,
                      selected: currentIndex == 1,
                      onTap: () => onSelectTab(1),
                    ),
                  ),
                  // Center spacer for the elevated circular + button.
                  const SizedBox(width: 72),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.pie_chart_outline_rounded,
                      selectedIcon: Icons.pie_chart_rounded,
                      label: l10n.navReports,
                      selected: currentIndex == 2,
                      onTap: () => onSelectTab(2),
                    ),
                  ),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.settings_outlined,
                      selectedIcon: Icons.settings_rounded,
                      label: l10n.navSettings,
                      selected: currentIndex == 3,
                      onTap: () => onSelectTab(3),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: -22,
                child: Semantics(
                  button: true,
                  label: l10n.quickAddLabel,
                  child: PouchyPressable(
                    pressedScale: 0.92,
                    child: Tooltip(
                      message: l10n.quickAddLabel,
                      child: Container(
                        width: 64,
                        height: 64,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Material(
                          color: semantics.fabOlive,
                          shape: const CircleBorder(),
                          elevation: isLight ? 4 : 0,
                          shadowColor: semantics.fabOlive.withValues(
                            alpha: 0.4,
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onQuickAdd,
                            child: Icon(
                              Icons.add_rounded,
                              color: scheme.onPrimary,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? selectedIcon : icon, color: color, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Isolated privacy toggle so toggling balance masking never rebuilds the shell.
class _PrivacyToggleButton extends ConsumerWidget {
  const _PrivacyToggleButton({required this.tooltip});

  final String tooltip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPrivate = ref.watch(privacyModeProvider);
    final duration = PouchyMotion.resolve(context, PouchyMotion.fast);

    return IconButton(
      tooltip: tooltip,
      onPressed: () => ref.read(privacyModeProvider.notifier).toggle(),
      icon: AnimatedSwitcher(
        duration: duration,
        switchInCurve: PouchyMotion.easeOut,
        switchOutCurve: PouchyMotion.easeOut,
        child: Icon(
          isPrivate ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          key: ValueKey(isPrivate),
        ),
      ),
    );
  }
}
