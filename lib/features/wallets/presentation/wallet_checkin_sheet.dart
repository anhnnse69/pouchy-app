import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';
import '../data/wallet_checkin_repository.dart';
import '../domain/wallet_checkin_plan.dart';

/// Bottom sheet allowing per-wallet Balance Check-in against Real Balance
/// (PRD H-05).
class WalletCheckinSheet extends ConsumerStatefulWidget {
  const WalletCheckinSheet({super.key, required this.wallet});

  final Wallet wallet;

  @override
  ConsumerState<WalletCheckinSheet> createState() => _WalletCheckinSheetState();
}

class _WalletCheckinSheetState extends ConsumerState<WalletCheckinSheet> {
  final _amountController = TextEditingController();
  WalletCheckinContext? _context;
  CheckinResolution? _selectedResolution;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadContext();
  }

  Future<void> _loadContext() async {
    final ctx = await ref
        .read(walletCheckinRepositoryProvider)
        .getContext(widget.wallet.id);
    if (!mounted) return;
    setState(() {
      _context = ctx;
      _amountController.text = MoneyFormat.formatVnd(
        ctx.ledgerRealBalance < 0 ? 0 : ctx.ledgerRealBalance,
      ).replaceAll(' đ', '');
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  WalletCheckinPlan? _buildPlan() {
    final ctx = _context;
    if (ctx == null) return null;
    final reported = VndInputFormatter.parseDigits(_amountController.text);
    final dailyLimit =
        ref.read(dashboardSnapshotProvider).valueOrNull?.result.dailyLimit ?? 0;
    return WalletCheckinPlanner.plan(
      ledgerRealBalance: ctx.ledgerRealBalance,
      reportedBalance: reported,
      today: LocalDate.fromDateTime(DateTime.now()),
      lastCheckpointDate: ctx.lastCheckpointDate,
      dailyLimit: dailyLimit,
    );
  }

  Future<void> _submit(WalletCheckinPlan plan) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final resolution = _selectedResolution ?? plan.recommendedResolution;
      await ref
          .read(walletCheckinRepositoryProvider)
          .applyCheckin(
            checkpointId: 'chk_${widget.wallet.id}_$now',
            walletId: widget.wallet.id,
            plan: plan,
            resolution: resolution,
            today: LocalDate.fromDateTime(DateTime.now()),
            nowEpochMs: now,
          );
      ref.invalidate(walletBalancesProvider);
      ref.invalidate(dashboardSnapshotProvider);
      ref.invalidate(recentTransactionsProvider);
      ref.invalidate(allTransactionsProvider);
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ctx = _context;
    final plan = _buildPlan();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: ctx == null || plan == null
            ? const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.walletCheckinTitle(widget.wallet.name),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.walletCheckinLedgerLabel}: '
                      '${MoneyFormat.formatVnd(ctx.ledgerRealBalance)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    VndCurrencyField(
                      controller: _amountController,
                      labelText: l10n.walletCheckinActualLabel,
                      onChanged: (_) => setState(() {
                        _selectedResolution = null;
                      }),
                    ),
                    const SizedBox(height: 14),
                    if (plan.diff == 0)
                      Text(
                        l10n.walletCheckinMatched,
                        style: theme.textTheme.bodyMedium,
                      )
                    else if (plan.isFirstCheckin)
                      Text(
                        l10n.walletCheckinFirstNotice,
                        style: theme.textTheme.bodyMedium,
                      )
                    else if (plan.diff > 0)
                      _ResolutionSelector(
                        selected:
                            _selectedResolution ?? plan.recommendedResolution,
                        options: [
                          (
                            CheckinResolution.bundledExpense,
                            l10n.walletCheckinOptionBundled,
                          ),
                          (
                            CheckinResolution.adjustOnly,
                            l10n.walletCheckinOptionAdjust,
                          ),
                        ],
                        onChanged: (r) =>
                            setState(() => _selectedResolution = r),
                      )
                    else
                      _ResolutionSelector(
                        selected:
                            _selectedResolution ?? plan.recommendedResolution,
                        options: [
                          (
                            CheckinResolution.forgottenIncome,
                            l10n.walletCheckinOptionIncome,
                          ),
                          (
                            CheckinResolution.adjustOnly,
                            l10n.walletCheckinOptionAdjust,
                          ),
                        ],
                        onChanged: (r) =>
                            setState(() => _selectedResolution = r),
                      ),
                    const SizedBox(height: 18),
                    PouchyPrimaryButton(
                      label: l10n.confirmAction,
                      loading: _saving,
                      onPressed: () => _submit(plan),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ResolutionSelector extends StatelessWidget {
  const _ResolutionSelector({
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  final CheckinResolution selected;
  final List<(CheckinResolution, String)> options;
  final ValueChanged<CheckinResolution> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (value, label) in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: selected == value
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              leading: Icon(
                selected == value
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected == value
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              title: Text(label),
              onTap: () => onChanged(value),
            ),
          ),
      ],
    );
  }
}
