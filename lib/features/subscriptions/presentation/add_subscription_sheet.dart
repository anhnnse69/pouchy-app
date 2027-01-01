import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';

/// Compact bottom sheet to create a monthly fixed bill / subscription (PRD H-06).
class AddSubscriptionSheet extends ConsumerStatefulWidget {
  const AddSubscriptionSheet({super.key, required this.wallets});

  final List<Wallet> wallets;

  @override
  ConsumerState<AddSubscriptionSheet> createState() =>
      _AddSubscriptionSheetState();
}

class _AddSubscriptionSheetState extends ConsumerState<AddSubscriptionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  late String _walletId;
  int _billingDay = DateTime.now().day;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _walletId = widget.wallets.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      unawaited(HapticFeedback.mediumImpact());
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      final today = LocalDate.fromDateTime(DateTime.now());
      final amount = VndInputFormatter.parseDigits(_amountController.text);

      await ref
          .read(subscriptionRepositoryProvider)
          .addSubscription(
            id: 'sub_$now',
            name: _nameController.text.trim(),
            type: 'expense',
            currentAmount: amount,
            walletId: _walletId,
            billingCycle: 'monthly',
            billingDay: _billingDay,
            executionMode: 'prompt_confirm',
            effectiveFrom: today,
            nowEpochMs: now,
          );
      ref.invalidate(activeSubscriptionsProvider);
      ref.invalidate(pendingSubscriptionOccurrencesProvider);
      ref.invalidate(dashboardSnapshotProvider);
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.subscriptionsAddTitle,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.subscriptionsNameLabel,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.subscriptionsNameLabel
                      : null,
                ),
                const SizedBox(height: 12),
                VndCurrencyField(
                  controller: _amountController,
                  labelText: l10n.txAmountLabel,
                  validator: (v) => VndInputFormatter.parseDigits(v ?? '') <= 0
                      ? l10n.validationInvalidAmount
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _walletId,
                  decoration: InputDecoration(labelText: l10n.txWalletLabel),
                  items: [
                    for (final w in widget.wallets)
                      DropdownMenuItem(value: w.id, child: Text(w.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _walletId = v);
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  '${l10n.subscriptionsDayLabel}: $_billingDay',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                Slider(
                  value: _billingDay.toDouble(),
                  min: 1,
                  max: 31,
                  divisions: 30,
                  label: '$_billingDay',
                  onChanged: (v) => setState(() => _billingDay = v.round()),
                ),
                const SizedBox(height: 12),
                PouchyPrimaryButton(
                  label: l10n.saveButton,
                  loading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
