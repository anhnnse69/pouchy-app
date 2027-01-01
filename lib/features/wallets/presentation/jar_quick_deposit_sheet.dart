import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';

/// Quick bottom sheet for depositing funds into an active Savings Jar.
class JarQuickDepositSheet extends ConsumerStatefulWidget {
  const JarQuickDepositSheet({super.key, required this.jar});

  final SavingsJar jar;

  @override
  ConsumerState<JarQuickDepositSheet> createState() =>
      _JarQuickDepositSheetState();
}

class _JarQuickDepositSheetState extends ConsumerState<JarQuickDepositSheet> {
  final _amountController = TextEditingController();
  String? _walletId;
  bool _countsTowardBudget = true;
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int _parseAmount() => VndInputFormatter.parseDigits(_amountController.text);

  void _setAmount(int amount) {
    unawaited(HapticFeedback.selectionClick());
    _amountController.text = MoneyFormat.formatVnd(amount).replaceAll(' đ', '');
    setState(() {});
  }

  Future<void> _save() async {
    final amount = _parseAmount();
    if (amount <= 0 || _walletId == null || _saving) return;

    setState(() => _saving = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      await ref
          .read(transactionRepositoryProvider)
          .addTransaction(
            id: 'tx_jar_$nowMs',
            type: 'jar_deposit',
            amount: amount,
            walletId: _walletId!,
            jarId: widget.jar.id,
            countsTowardBudget: _countsTowardBudget,
            note: widget.jar.name,
            occurredAtMs: nowMs,
            entryMode: 'piggy_drop',
            nowEpochMs: nowMs,
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final wallets = ref.watch(activeWalletsProvider).valueOrNull ?? const [];
    _walletId ??= wallets.isNotEmpty ? wallets.first.id : null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.jarDepositTitle} · ${widget.jar.name}',
              style: theme.textTheme.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            VndCurrencyField(
              controller: _amountController,
              labelText: l10n.txAmountLabel,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            QuickActionChips(
              items: [
                (
                  label: l10n.txQuickAddThousand(20),
                  onPressed: () => _setAmount(_parseAmount() + 20000),
                ),
                (
                  label: l10n.txQuickAddThousand(50),
                  onPressed: () => _setAmount(_parseAmount() + 50000),
                ),
                (
                  label: l10n.txQuickAddThousand(100),
                  onPressed: () => _setAmount(_parseAmount() + 100000),
                ),
              ],
            ),
            if (wallets.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _walletId,
                decoration: InputDecoration(labelText: l10n.txWalletLabel),
                items: [
                  for (final w in wallets)
                    DropdownMenuItem(
                      value: w.id,
                      child: Text(w.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _walletId = v),
              ),
            ],
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.jarDepositCountsBudget,
                style: theme.textTheme.bodyMedium,
              ),
              value: _countsTowardBudget,
              onChanged: (v) => setState(() => _countsTowardBudget = v),
            ),
            const SizedBox(height: 12),
            PouchyPrimaryButton(
              label: l10n.saveButton,
              loading: _saving,
              onPressed: _parseAmount() <= 0 ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
