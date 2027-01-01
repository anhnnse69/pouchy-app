import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/presentation/quick_add_sheet.dart';
import '../domain/cycle_report_calculator.dart';

/// Warm Organic Reports tab featuring a Pastel 50/30/20 Donut Chart (including
/// a welcoming preview donut + quick-add CTA when empty), budget progress,
/// daily cashflow trend, and category ranking.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final txsAsync = ref.watch(allTransactionsProvider);
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final snapshot = ref.watch(dashboardSnapshotProvider).valueOrNull;

    return txsAsync.when(
      loading: () => const PouchyLoadingView(),
      error: (e, _) => PouchyErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(allTransactionsProvider),
      ),
      data: (txs) {
        if (txs.isEmpty) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              PouchyStaggeredReveal(
                index: 0,
                child: Column(
                  children: [
                    SizedBox(
                      width: 196,
                      height: 196,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(196, 196),
                            painter: _PastelDonutPainter(
                              needs: 50,
                              wants: 30,
                              savings: 20,
                              needsColor: semantics.needs.withValues(
                                alpha: 0.45,
                              ),
                              wantsColor: semantics.apricotPanel,
                              savingsColor: semantics.mintPanel,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '50 / 30 / 20',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _LegendDot(
                          color: semantics.needs.withValues(alpha: 0.65),
                          label: l10n.reportsBucketNeeds,
                        ),
                        _LegendDot(
                          color: semantics.apricotPanel,
                          label: l10n.reportsBucketWants,
                        ),
                        _LegendDot(
                          color: semantics.mintPanel,
                          label: l10n.reportsBucketSavings,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.reportsEmptyTitle,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.reportsEmptyMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    PouchyPrimaryButton(
                      label: l10n.reportsAddFirstTx,
                      icon: Icons.add_rounded,
                      onPressed: () => _openQuickAdd(context),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final categories = categoriesAsync.valueOrNull ?? const [];
        final report = CycleReportCalculator.calculate(
          transactions: txs,
          categories: categories,
          cycleRange: snapshot?.cycleRange,
          uncategorizedLabel: l10n.txTypeExpense,
        );

        final cycleBudget = snapshot?.cycleBudget ?? 0;
        final cycleSpent = snapshot?.cycleSpent ?? report.totalExpense;
        final budgetPct = cycleBudget > 0
            ? ((cycleSpent * 100) / cycleBudget).round()
            : 0;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            // Cashflow Summary Card
            PouchyStaggeredReveal(
              index: 0,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryMetric(
                              label: l10n.reportsTotalIncome,
                              amount: report.totalIncome,
                              color: semantics.income,
                              icon: Icons.arrow_downward_rounded,
                            ),
                          ),
                          Container(
                            height: 40,
                            width: 1,
                            color: theme.colorScheme.outlineVariant,
                          ),
                          Expanded(
                            child: _SummaryMetric(
                              label: l10n.reportsTotalExpense,
                              amount: report.totalExpense,
                              color: semantics.danger,
                              icon: Icons.arrow_upward_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.reportsNetCashflow,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: AmountText(
                              report.netCashflow,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: report.netCashflow >= 0
                                    ? semantics.income
                                    : semantics.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (cycleBudget > 0) ...[
              const SizedBox(height: 14),
              PouchyStaggeredReveal(
                index: 1,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.reportsBudgetProgressTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$budgetPct%',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: budgetPct > 100
                                    ? semantics.danger
                                    : theme.colorScheme.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        PouchyAnimatedProgressBar(
                          value: cycleSpent / cycleBudget,
                          minHeight: 8,
                          color: budgetPct > 100
                              ? semantics.danger
                              : theme.colorScheme.primary,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHigh,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.reportsBudgetUsedPct(budgetPct),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),
            SectionHeader(
              title: l10n.reportsBucketSectionTitle,
              subtitle: l10n.reportsBucketSectionSubtitle,
            ),
            const SizedBox(height: 10),

            if (report.bucketTotal > 0) ...[
              Center(
                child: SizedBox(
                  width: 156,
                  height: 156,
                  child: CustomPaint(
                    painter: _PastelDonutPainter(
                      needs: report.needsAmount.toDouble(),
                      wants: report.wantsAmount.toDouble(),
                      savings: report.savingsAmount.toDouble(),
                      needsColor: semantics.needs,
                      wantsColor: semantics.wants,
                      savingsColor: semantics.savings,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            _BucketProgressCard(
              title: l10n.reportsBucketNeeds,
              subtitle: l10n.reportsBucketNeedsDesc,
              spentAmount: report.needsAmount,
              share: report.bucketTotal > 0
                  ? report.needsAmount / report.bucketTotal
                  : 0,
              color: semantics.needs,
            ),
            const SizedBox(height: 8),
            _BucketProgressCard(
              title: l10n.reportsBucketWants,
              subtitle: l10n.reportsBucketWantsDesc,
              spentAmount: report.wantsAmount,
              share: report.bucketTotal > 0
                  ? report.wantsAmount / report.bucketTotal
                  : 0,
              color: semantics.wants,
            ),
            const SizedBox(height: 8),
            _BucketProgressCard(
              title: l10n.reportsBucketSavings,
              subtitle: l10n.reportsBucketSavingsDesc,
              spentAmount: report.savingsAmount,
              share: report.bucketTotal > 0
                  ? report.savingsAmount / report.bucketTotal
                  : 0,
              color: semantics.savings,
            ),

            if (report.dailyTrend.isNotEmpty) ...[
              const SizedBox(height: 22),
              SectionHeader(
                title: l10n.reportsTrendTitle,
                subtitle: l10n.reportsTrendSubtitle,
              ),
              const SizedBox(height: 8),
              _DailyTrendCard(points: report.dailyTrend),
            ],

            const SizedBox(height: 22),
            SectionHeader(
              title: l10n.reportsCategorySectionTitle,
              subtitle: l10n.reportsCategorySectionSubtitle,
            ),
            const SizedBox(height: 8),

            if (report.categories.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.reportsCategoryEmpty,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              )
            else
              for (final item in report.categories)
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
                                item.categoryName,
                                style: theme.textTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            AmountText(
                              item.amount,
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        PouchyAnimatedProgressBar(
                          value: report.totalExpense > 0
                              ? item.amount / report.totalExpense
                              : 0.0,
                          minHeight: 6,
                          color: theme.colorScheme.primary,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHigh,
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _PastelDonutPainter extends CustomPainter {
  const _PastelDonutPainter({
    required this.needs,
    required this.wants,
    required this.savings,
    required this.needsColor,
    required this.wantsColor,
    required this.savingsColor,
  });

  final double needs;
  final double wants;
  final double savings;
  final Color needsColor;
  final Color wantsColor;
  final Color savingsColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = needs + wants + savings;
    if (total <= 0) return;

    final strokeWidth = size.width * 0.14;
    final rect = Offset.zero & size;
    final insetRect = rect.deflate(strokeWidth / 2);
    const gap = 0.06;

    final segments = [
      (value: needs, color: needsColor),
      (value: wants, color: wantsColor),
      (value: savings, color: savingsColor),
    ].where((s) => s.value > 0).toList();

    var startAngle = -math.pi / 2;
    for (final seg in segments) {
      final rawSweep = (seg.value / total) * (2 * math.pi);
      final sweep = math.max(0.05, rawSweep - (segments.length > 1 ? gap : 0));
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(insetRect, startAngle, sweep, false, paint);
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PastelDonutPainter oldDelegate) {
    return oldDelegate.needs != needs ||
        oldDelegate.wants != wants ||
        oldDelegate.savings != savings ||
        oldDelegate.needsColor != needsColor;
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final int amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AmountText(
          amount,
          style: theme.textTheme.titleMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _BucketProgressCard extends StatelessWidget {
  const _BucketProgressCard({
    required this.title,
    required this.subtitle,
    required this.spentAmount,
    required this.share,
    required this.color,
  });

  final String title;
  final String subtitle;
  final int spentAmount;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (share * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AmountText(
                  spentAmount,
                  style: theme.textTheme.titleSmall?.copyWith(color: color),
                ),
                Text(
                  '$pct%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class _DailyTrendCard extends StatelessWidget {
  const _DailyTrendCard({required this.points});

  final List<DailyCashflowPoint> points;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    var maxVal = 1;
    for (final p in points) {
      maxVal = math.max(maxVal, math.max(p.income, p.expense));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _LegendDot(
                  color: semantics.income,
                  label: l10n.reportsTotalIncome,
                ),
                _LegendDot(
                  color: semantics.danger,
                  label: l10n.reportsTotalExpense,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 116,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final p in points)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _BarColumn(
                                  ratio: p.income / maxVal,
                                  color: semantics.income,
                                ),
                                const SizedBox(width: 3),
                                _BarColumn(
                                  ratio: p.expense / maxVal,
                                  color: semantics.danger,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${p.date.day}/${p.date.month}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: ratio.clamp(0.06, 1.0),
      child: Container(
        width: 10,
        decoration: BoxDecoration(
          color: ratio == 0 ? color.withValues(alpha: 0.15) : color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
