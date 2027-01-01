import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';

/// Thumb-friendly Quick Add modal bottom sheet for logging Expense, Income,
/// or Internal Transfer in 3-5 seconds.
class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key});

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  String _txType = 'expense';
  String? _walletId;
  String? _toWalletId;
  String? _categoryId;
  DateTime _selectedDate = DateTime.now();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int _parseAmount() => VndInputFormatter.parseDigits(_amountController.text);

  void _setFormattedAmount(int amount) {
    _amountController.text = amount <= 0
        ? ''
        : MoneyFormat.formatVnd(amount).replaceAll(' đ', '');
    setState(() {});
  }

  void _appendAmount(int delta) {
    HapticFeedback.selectionClick();
    _setFormattedAmount(_parseAmount() + delta);
  }

  void _multiplyByThousand() {
    final current = _parseAmount();
    if (current > 0) {
      HapticFeedback.selectionClick();
      _setFormattedAmount(current * 1000);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          now.hour,
          now.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    final amount = _parseAmount();
    if (amount <= 0 || _walletId == null || _saving) return;
    if (_txType == 'transfer' &&
        (_toWalletId == null || _toWalletId == _walletId)) {
      return;
    }

    setState(() => _saving = true);
    try {
      await HapticFeedback.mediumImpact();
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      final occurredMs = _selectedDate.toUtc().millisecondsSinceEpoch;
      await ref
          .read(transactionRepositoryProvider)
          .addTransaction(
            id: 'tx_$nowMs',
            type: _txType,
            amount: amount,
            walletId: _walletId!,
            toWalletId: _txType == 'transfer' ? _toWalletId : null,
            categoryId: _txType == 'transfer' ? null : _categoryId,
            note: _noteController.text.trim(),
            occurredAtMs: occurredMs,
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
    final allCategories =
        ref.watch(activeCategoriesProvider).valueOrNull ?? const [];
    final filteredCategories = allCategories
        .where((c) => c.type == _txType && c.isSystem == 0)
        .take(8)
        .toList();

    _walletId ??= wallets.isNotEmpty ? wallets.first.id : null;
    if (_txType == 'transfer' && wallets.length >= 2) {
      if (_toWalletId == null || _toWalletId == _walletId) {
        _toWalletId = wallets.firstWhere((w) => w.id != _walletId).id;
      }
    }
    if (_txType != 'transfer' &&
        filteredCategories.isNotEmpty &&
        !filteredCategories.any((c) => c.id == _categoryId)) {
      _categoryId = filteredCategories.first.id;
    }

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final isToday = _isSameDay(_selectedDate, now);
    final isYesterday = _isSameDay(_selectedDate, yesterday);
    final customDateLabel =
        '${_selectedDate.day.toString().padLeft(2, '0')}/'
        '${_selectedDate.month.toString().padLeft(2, '0')}';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: 'expense',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.txTypeExpense, maxLines: 1),
                    ),
                  ),
                  ButtonSegment(
                    value: 'income',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.txTypeIncome, maxLines: 1),
                    ),
                  ),
                  ButtonSegment(
                    value: 'transfer',
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.txTypeTransfer, maxLines: 1),
                    ),
                  ),
                ],
                selected: {_txType},
                onSelectionChanged: (sel) => setState(() {
                  _txType = sel.first;
                  _categoryId = null;
                }),
              ),
              const SizedBox(height: 16),
              VndCurrencyField(
                controller: _amountController,
                labelText: l10n.txAmountLabel,
                autofocus: true,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              QuickActionChips(
                items: [
                  (
                    label: l10n.txQuickMultiplyThousand,
                    onPressed: _multiplyByThousand,
                  ),
                  (
                    label: l10n.txQuickAddThousand(10),
                    onPressed: () => _appendAmount(10000),
                  ),
                  (
                    label: l10n.txQuickAddThousand(50),
                    onPressed: () => _appendAmount(50000),
                  ),
                  (
                    label: l10n.txQuickAddThousand(100),
                    onPressed: () => _appendAmount(100000),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (wallets.isNotEmpty)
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
              if (_txType == 'transfer' && wallets.length >= 2) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _toWalletId,
                  decoration: InputDecoration(labelText: l10n.txToWalletLabel),
                  items: [
                    for (final w in wallets)
                      if (w.id != _walletId)
                        DropdownMenuItem(
                          value: w.id,
                          child: Text(w.name, overflow: TextOverflow.ellipsis),
                        ),
                  ],
                  onChanged: (v) => setState(() => _toWalletId = v),
                ),
              ],
              if (_txType != 'transfer' && filteredCategories.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(l10n.txCategoryLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final cat in filteredCategories)
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: _categoryId == cat.id,
                        onSelected: (_) => setState(() => _categoryId = cat.id),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(l10n.txDateLabel, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    label: Text(l10n.txDateToday),
                    selected: isToday,
                    onSelected: (_) => setState(() => _selectedDate = now),
                  ),
                  ChoiceChip(
                    label: Text(l10n.txDateYesterday),
                    selected: isYesterday,
                    onSelected: (_) =>
                        setState(() => _selectedDate = yesterday),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(
                      !isToday && !isYesterday
                          ? customDateLabel
                          : l10n.txDateOther,
                    ),
                    onPressed: _pickCustomDate,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: l10n.txNoteLabel),
              ),
              const SizedBox(height: 16),
              PouchyPrimaryButton(
                label: l10n.saveButton,
                loading: _saving,
                onPressed: _parseAmount() <= 0 ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
