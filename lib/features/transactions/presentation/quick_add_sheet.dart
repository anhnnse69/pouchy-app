import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/icon_registry.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/pouchy_motion.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';

/// Warm Organic Paper-Craft Quick Add bottom sheet.
///
/// Top Cream panel: sliding pill switcher + huge centered `Cabin` VND input +
/// quick-add chips. Bottom asymmetric curved panel morphs color by type
/// (Warm Apricot / Mint Sage / Soft Slate) with a 4-column category grid and
/// keyboard-pinned Save CTA.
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
    unawaited(HapticFeedback.selectionClick());
    _setFormattedAmount(_parseAmount() + delta);
  }

  void _multiplyByThousand() {
    final current = _parseAmount();
    if (current > 0) {
      unawaited(HapticFeedback.selectionClick());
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
      unawaited(HapticFeedback.mediumImpact());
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
    final semantics = PouchySemanticColors.of(context);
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

    final morphColor = switch (_txType) {
      'income' => semantics.mintPanel,
      'transfer' => semantics.slatePanel,
      _ => semantics.apricotPanel,
    };

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final isToday = _isSameDay(_selectedDate, now);
    final isYesterday = _isSameDay(_selectedDate, yesterday);
    final customDateLabel =
        '${_selectedDate.day.toString().padLeft(2, '0')}/'
        '${_selectedDate.month.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Cream section: drag handle, pill switcher, huge amount
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 14),
                    PouchyPillSwitcher<String>(
                      selected: _txType,
                      items: [
                        (
                          value: 'expense',
                          label: l10n.txTypeExpense,
                          icon: null,
                        ),
                        (value: 'income', label: l10n.txTypeIncome, icon: null),
                        (
                          value: 'transfer',
                          label: l10n.txTypeTransfer,
                          icon: null,
                        ),
                      ],
                      onChanged: (next) => setState(() {
                        _txType = next;
                        _categoryId = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amountController,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [VndInputFormatter()],
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: '0 ${l10n.currencySymbolVnd}',
                        suffixText: _amountController.text.isEmpty
                            ? null
                            : l10n.currencySymbolVnd,
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 6),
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
                  ],
                ),
              ),

              // Bottom asymmetric curved morphing panel
              Flexible(
                child: AnimatedContainer(
                  duration: PouchyMotion.resolve(context, PouchyMotion.morph),
                  curve: PouchyMotion.easeOut,
                  decoration: BoxDecoration(
                    color: morphColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_txType != 'transfer' &&
                                  filteredCategories.isNotEmpty) ...[
                                Text(
                                  l10n.txCategoryLabel,
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: 10),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filteredCategories.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 4,
                                        mainAxisSpacing: 8,
                                        crossAxisSpacing: 8,
                                        childAspectRatio: 0.92,
                                      ),
                                  itemBuilder: (context, index) {
                                    final cat = filteredCategories[index];
                                    final selected = _categoryId == cat.id;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        unawaited(
                                          HapticFeedback.selectionClick(),
                                        );
                                        setState(() => _categoryId = cat.id);
                                      },
                                      child: AnimatedContainer(
                                        duration: PouchyMotion.resolve(
                                          context,
                                          PouchyMotion.fast,
                                        ),
                                        curve: PouchyMotion.easeOut,
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? theme.colorScheme.primary
                                              : theme
                                                    .colorScheme
                                                    .surfaceContainerLowest
                                                    .withValues(alpha: 0.78),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              IconRegistry.forKey(cat.iconKey),
                                              size: 20,
                                              color: selected
                                                  ? theme.colorScheme.onPrimary
                                                  : theme.colorScheme.onSurface,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              cat.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: selected
                                                        ? theme
                                                              .colorScheme
                                                              .onPrimary
                                                        : theme
                                                              .colorScheme
                                                              .onSurface,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 14),
                              ],
                              if (wallets.isNotEmpty)
                                DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _walletId,
                                  decoration: InputDecoration(
                                    labelText: l10n.txWalletLabel,
                                    fillColor: theme
                                        .colorScheme
                                        .surfaceContainerLowest
                                        .withValues(alpha: 0.85),
                                  ),
                                  items: [
                                    for (final w in wallets)
                                      DropdownMenuItem(
                                        value: w.id,
                                        child: Text(
                                          w.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _walletId = v),
                                ),
                              if (_txType == 'transfer' &&
                                  wallets.length >= 2) ...[
                                const SizedBox(height: 10),
                                DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _toWalletId,
                                  decoration: InputDecoration(
                                    labelText: l10n.txToWalletLabel,
                                    fillColor: theme
                                        .colorScheme
                                        .surfaceContainerLowest
                                        .withValues(alpha: 0.85),
                                  ),
                                  items: [
                                    for (final w in wallets)
                                      if (w.id != _walletId)
                                        DropdownMenuItem(
                                          value: w.id,
                                          child: Text(
                                            w.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _toWalletId = v),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    showCheckmark: false,
                                    label: Text(l10n.txDateToday),
                                    selected: isToday,
                                    onSelected: (_) =>
                                        setState(() => _selectedDate = now),
                                  ),
                                  ChoiceChip(
                                    showCheckmark: false,
                                    label: Text(l10n.txDateYesterday),
                                    selected: isYesterday,
                                    onSelected: (_) => setState(
                                      () => _selectedDate = yesterday,
                                    ),
                                  ),
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 15,
                                    ),
                                    label: Text(
                                      !isToday && !isYesterday
                                          ? customDateLabel
                                          : l10n.txDateOther,
                                    ),
                                    onPressed: _pickCustomDate,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _noteController,
                                decoration: InputDecoration(
                                  labelText: l10n.txNoteLabel,
                                  fillColor: theme
                                      .colorScheme
                                      .surfaceContainerLowest
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Sticky Save CTA pinned directly above the keyboard
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                        child: PouchyPrimaryButton(
                          label: l10n.saveButton,
                          loading: _saving,
                          onPressed: _parseAmount() <= 0 ? null : _save,
                        ),
                      ),
                    ],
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
