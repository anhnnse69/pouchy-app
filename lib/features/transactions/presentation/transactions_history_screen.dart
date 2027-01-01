import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/pouchy_primary_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/vnd_currency_field.dart';
import '../../../l10n/app_localizations.dart';
import 'quick_add_sheet.dart';

/// Full-featured Transaction History screen with real-time search, type,
/// category, and cycle filtering, editing, and swipe-to-delete with Undo.
class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  String _searchQuery = '';
  String _selectedType = 'all';
  String? _selectedCategoryId;
  bool _currentCycleOnly = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final txsAsync = ref.watch(allTransactionsProvider);
    final categories =
        ref.watch(activeCategoriesProvider).valueOrNull ?? const [];
    final categoryNames = {for (final c in categories) c.id: c.name};
    final cycleRange = ref
        .watch(dashboardSnapshotProvider)
        .valueOrNull
        ?.cycleRange;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeRecentTransactionsTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.quickAddLabel,
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => const QuickAddSheet(),
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.historySearchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (cycleRange != null) ...[
                        FilterChip(
                          label: Text(
                            _currentCycleOnly
                                ? l10n.historyFilterCurrentCycle
                                : l10n.historyFilterAllTime,
                          ),
                          selected: _currentCycleOnly,
                          onSelected: (v) =>
                              setState(() => _currentCycleOnly = v),
                        ),
                        const SizedBox(width: 8),
                      ],
                      FilterChip(
                        label: Text(l10n.txTypeAll),
                        selected: _selectedType == 'all',
                        onSelected: (_) =>
                            setState(() => _selectedType = 'all'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(l10n.txTypeExpense),
                        selected: _selectedType == 'expense',
                        onSelected: (_) =>
                            setState(() => _selectedType = 'expense'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(l10n.txTypeIncome),
                        selected: _selectedType == 'income',
                        onSelected: (_) =>
                            setState(() => _selectedType = 'income'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(l10n.txTypeTransfer),
                        selected: _selectedType == 'transfer',
                        onSelected: (_) =>
                            setState(() => _selectedType = 'transfer'),
                      ),
                    ],
                  ),
                ),
                if (categories.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(l10n.historyFilterAllCategories),
                          selected: _selectedCategoryId == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategoryId = null),
                        ),
                        const SizedBox(width: 8),
                        for (final cat in categories.where(
                          (c) => c.isSystem == 0,
                        )) ...[
                          ChoiceChip(
                            label: Text(cat.name),
                            selected: _selectedCategoryId == cat.id,
                            onSelected: (_) =>
                                setState(() => _selectedCategoryId = cat.id),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: txsAsync.when(
              loading: () => const PouchyLoadingView(),
              error: (e, _) => PouchyErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(allTransactionsProvider),
              ),
              data: (allTxs) {
                final filtered = allTxs.where((tx) {
                  if (_selectedType != 'all' && tx.type != _selectedType) {
                    return false;
                  }
                  if (_selectedCategoryId != null &&
                      tx.categoryId != _selectedCategoryId) {
                    return false;
                  }
                  if (_currentCycleOnly && cycleRange != null) {
                    final txDate = LocalDate.fromDateTime(
                      DateTime.fromMillisecondsSinceEpoch(
                        tx.occurredAt,
                        isUtc: true,
                      ).toLocal(),
                    );
                    if (txDate.compareTo(cycleRange.startDate) < 0 ||
                        txDate.compareTo(cycleRange.endDate) > 0) {
                      return false;
                    }
                  }
                  if (_searchQuery.isNotEmpty) {
                    final queryLower = _searchQuery.toLowerCase();
                    final noteMatches = tx.note.toLowerCase().contains(
                      queryLower,
                    );
                    final catName = (categoryNames[tx.categoryId] ?? '')
                        .toLowerCase();
                    return noteMatches || catName.contains(queryLower);
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  final hasFilters =
                      _searchQuery.isNotEmpty ||
                      _selectedType != 'all' ||
                      _selectedCategoryId != null ||
                      _currentCycleOnly;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.historyEmptyTitle,
                        message: hasFilters
                            ? l10n.historyEmptySearch
                            : l10n.homeNoTransactions,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final tx = filtered[index];
                    return _HistoryTile(
                      key: ValueKey(tx.id),
                      tx: tx,
                      categoryName: categoryNames[tx.categoryId],
                      l10n: l10n,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({
    super.key,
    required this.tx,
    required this.categoryName,
    required this.l10n,
  });

  final Transaction tx;
  final String? categoryName;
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

    final iconData = switch (tx.type) {
      'expense' => Icons.arrow_upward_rounded,
      'income' => Icons.arrow_downward_rounded,
      'transfer' => Icons.swap_horiz_rounded,
      'jar_deposit' => Icons.savings_outlined,
      'jar_withdraw' => Icons.account_balance_wallet_outlined,
      _ => Icons.attach_money_rounded,
    };

    final fallbackLabel = switch (tx.type) {
      'expense' => l10n.txTypeExpense,
      'income' => l10n.txTypeIncome,
      'transfer' => l10n.txTypeTransfer,
      'jar_deposit' => l10n.txTypeJarDeposit,
      'jar_withdraw' => l10n.txTypeJarWithdraw,
      _ => tx.type,
    };

    final date = DateTime.fromMillisecondsSinceEpoch(
      tx.occurredAt,
      isUtc: true,
    ).toLocal();
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    final subtitleText = categoryName != null
        ? '$categoryName · $dateStr'
        : dateStr;

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(l10n.txDeleteConfirmTitle),
                content: Text(l10n.txDeleteConfirmMessage),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(l10n.cancelAction),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l10n.deleteAction),
                  ),
                ],
              ),
            ) ??
            false;
      },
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
              child: Icon(iconData, color: amountColor, size: 20),
            ),
          ),
          title: Text(
            tx.note.isEmpty ? (categoryName ?? fallbackLabel) : tx.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Text(
            subtitleText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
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

/// Modal bottom sheet to edit an existing transaction's amount, wallet, category,
/// date, and note.
class EditTransactionSheet extends ConsumerStatefulWidget {
  const EditTransactionSheet({super.key, required this.tx});

  final Transaction tx;

  @override
  ConsumerState<EditTransactionSheet> createState() =>
      _EditTransactionSheetState();
}

class _EditTransactionSheetState extends ConsumerState<EditTransactionSheet> {
  late String _txType;
  late String _walletId;
  String? _toWalletId;
  String? _categoryId;
  late DateTime _selectedDate;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _txType = widget.tx.type;
    _walletId = widget.tx.walletId;
    _toWalletId = widget.tx.toWalletId;
    _categoryId = widget.tx.categoryId;
    _selectedDate = DateTime.fromMillisecondsSinceEpoch(
      widget.tx.occurredAt,
      isUtc: true,
    ).toLocal();
    _amountController = TextEditingController(
      text: MoneyFormat.formatVnd(widget.tx.amount).replaceAll(' đ', ''),
    );
    _noteController = TextEditingController(text: widget.tx.note);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(_selectedDate.year - 5),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _confirmAndDelete(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.txDeleteConfirmTitle),
            content: Text(l10n.txDeleteConfirmMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancelAction),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.deleteAction),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;

    final repo = ref.read(transactionRepositoryProvider);
    await repo.softDelete(widget.tx.id);
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Text(l10n.transactionDeleted),
        action: SnackBarAction(
          label: l10n.undoAction,
          onPressed: () => repo.restore(widget.tx.id),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final amount = VndInputFormatter.parseDigits(_amountController.text);
    if (amount <= 0 || _saving) return;

    setState(() => _saving = true);
    try {
      await HapticFeedback.lightImpact();
      await ref
          .read(transactionRepositoryProvider)
          .updateTransaction(
            id: widget.tx.id,
            type: _txType,
            amount: amount,
            walletId: _walletId,
            toWalletId: _txType == 'transfer' ? _toWalletId : null,
            categoryId: _txType == 'transfer' ? null : _categoryId,
            note: _noteController.text.trim(),
            occurredAtMs: _selectedDate.toUtc().millisecondsSinceEpoch,
          );
      if (mounted) Navigator.pop(context);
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
        .toList();

    final effectiveCategoryId =
        filteredCategories.any((c) => c.id == _categoryId) ? _categoryId : null;
    final dateLabel =
        '${_selectedDate.day.toString().padLeft(2, '0')}/'
        '${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';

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
              Text(l10n.txEditTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              VndCurrencyField(
                controller: _amountController,
                labelText: l10n.txAmountLabel,
              ),
              const SizedBox(height: 12),
              if (wallets.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: wallets.any((w) => w.id == _walletId)
                      ? _walletId
                      : wallets.first.id,
                  decoration: InputDecoration(labelText: l10n.txWalletLabel),
                  items: [
                    for (final w in wallets)
                      DropdownMenuItem(value: w.id, child: Text(w.name)),
                  ],
                  onChanged: (v) => setState(() => _walletId = v!),
                ),
              if (filteredCategories.isNotEmpty && _txType != 'transfer') ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: effectiveCategoryId,
                  decoration: InputDecoration(labelText: l10n.txCategoryLabel),
                  items: [
                    for (final c in filteredCategories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text('${l10n.txDateLabel}: $dateLabel'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: l10n.txNoteLabel),
              ),
              const SizedBox(height: 20),
              PouchyPrimaryButton(
                label: l10n.saveButton,
                loading: _saving,
                onPressed: _save,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _saving ? null : () => _confirmAndDelete(l10n),
                icon: const Icon(Icons.delete_outline, size: 20),
                label: Text(l10n.deleteAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
