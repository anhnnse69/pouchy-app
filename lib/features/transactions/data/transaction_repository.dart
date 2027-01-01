import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../budgets/domain/budget_period_calculator.dart';

/// Aggregated cycle spending figures feeding [DailySafeToSpendCalculator].
final class CycleSpendingSummary {
  const CycleSpendingSummary({
    required this.priorDaysDailyExpenses,
    required this.priorDaysPiggyDrops,
    required this.todayDailyExpenses,
    required this.todayPiggyDrops,
  });

  final int priorDaysDailyExpenses;
  final int priorDaysPiggyDrops;
  final int todayDailyExpenses;
  final int todayPiggyDrops;
}

/// Persists and queries transactions while maintaining ledger invariants
/// (PRD H-01, H-02, H-04).
final class TransactionRepository {
  const TransactionRepository(this._db);

  final AppDatabase _db;

  /// Records an expense, income, or internal transfer atomically.
  ///
  /// Increments `categories.usage_count` when [categoryId] is provided so
  /// Quick Add surfaces the user's most-used categories first.
  Future<void> addTransaction({
    required String id,
    required String type,
    required int amount,
    required String walletId,
    String? toWalletId,
    String? jarId,
    String? categoryId,
    int jarFundedAmount = 0,
    bool countsTowardBudget = false,
    String note = '',
    required int occurredAtMs,
    String entryMode = 'itemized',
    String inputSource = 'manual',
    int? nowEpochMs,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be > 0');
    }
    if (jarFundedAmount < 0 || jarFundedAmount > amount) {
      throw ArgumentError.value(
        jarFundedAmount,
        'jarFundedAmount',
        'Must be between 0 and amount',
      );
    }
    if (type == 'transfer' && (toWalletId == null || toWalletId == walletId)) {
      throw ArgumentError.value(
        toWalletId,
        'toWalletId',
        'Transfer requires a distinct destination wallet',
      );
    }

    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;

    await _db.transaction(() async {
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: id,
              type: type,
              amount: amount,
              jarFundedAmount: Value(jarFundedAmount),
              countsTowardBudget: Value(countsTowardBudget ? 1 : 0),
              walletId: walletId,
              toWalletId: Value(toWalletId),
              jarId: Value(jarId),
              categoryId: Value(categoryId),
              note: Value(note),
              occurredAt: occurredAtMs,
              entryMode: Value(entryMode),
              inputSource: Value(inputSource),
              createdAt: now,
              updatedAt: now,
            ),
          );

      if (categoryId != null) {
        await _db.customStatement(
          'UPDATE categories SET usage_count = usage_count + 1, updated_at = ? '
          'WHERE id = ?',
          [now, categoryId],
        );
      }
    });
  }

  /// Logs a 1-tap Habit Preset (`quick_presets`) directly into the ledger.
  Future<void> logFromPreset({
    required String id,
    required QuickPreset preset,
    required int occurredAtMs,
    int? nowEpochMs,
  }) => addTransaction(
    id: id,
    type: preset.type,
    amount: preset.amount,
    walletId: preset.walletId,
    categoryId: preset.categoryId,
    jarId: preset.jarId,
    countsTowardBudget: preset.countsTowardBudget == 1,
    note: preset.label,
    occurredAtMs: occurredAtMs,
    entryMode: preset.type == 'jar_deposit' ? 'piggy_drop' : 'itemized',
    inputSource: 'preset',
    nowEpochMs: nowEpochMs,
  );

  /// Updates an existing transaction's core fields atomically.
  Future<void> updateTransaction({
    required String id,
    required String type,
    required int amount,
    required String walletId,
    String? toWalletId,
    String? jarId,
    String? categoryId,
    String note = '',
    int? occurredAtMs,
    int? nowEpochMs,
  }) async {
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        type: Value(type),
        amount: Value(amount),
        walletId: Value(walletId),
        toWalletId: Value(toWalletId),
        jarId: Value(jarId),
        categoryId: Value(categoryId),
        note: Value(note),
        occurredAt: occurredAtMs == null
            ? const Value.absent()
            : Value(occurredAtMs),
        updatedAt: Value(now),
      ),
    );
  }

  /// Soft-deletes a transaction so 5-second Undo and sync tombstones work.
  Future<void> softDelete(String id, {int? nowEpochMs}) async {
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  /// Restores a soft-deleted transaction (Undo Snackbar).
  Future<void> restore(String id, {int? nowEpochMs}) async {
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  /// Streams active transactions ordered newest-first.
  Stream<List<Transaction>> watchRecent({int limit = 30}) {
    final query = _db.select(_db.transactions)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
      ..limit(limit);
    return query.watch();
  }

  /// Streams all active transactions ordered newest-first (for History & Reports).
  Stream<List<Transaction>> watchAll() {
    final query = _db.select(_db.transactions)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return query.watch();
  }

  /// Computes daily vs prior-day non-fixed expenses (minus `jar_funded_amount`)
  /// and budget-counted piggy drops within [cycleRange] using local dates.
  Future<CycleSpendingSummary> getCycleSpendingSummary({
    required BudgetCycleRange cycleRange,
    required LocalDate today,
  }) async {
    final activeTx = await (_db.select(
      _db.transactions,
    )..where((t) => t.deletedAt.isNull())).get();

    var priorDaily = 0;
    var priorPiggy = 0;
    var todayDaily = 0;
    var todayPiggy = 0;

    for (final tx in activeTx) {
      final txDate = LocalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(
          tx.occurredAt,
          isUtc: true,
        ).toLocal(),
      );
      if (txDate.compareTo(cycleRange.startDate) < 0 ||
          txDate.compareTo(cycleRange.endDate) > 0) {
        continue;
      }

      final isToday = txDate == today;
      final isPrior = txDate.compareTo(today) < 0;

      if (tx.type == 'expense' && tx.entryMode != 'subscription') {
        final budgetCharge = tx.amount - tx.jarFundedAmount;
        if (isToday) {
          todayDaily += budgetCharge;
        } else if (isPrior) {
          priorDaily += budgetCharge;
        }
      } else if (tx.type == 'jar_deposit' && tx.countsTowardBudget == 1) {
        if (isToday) {
          todayPiggy += tx.amount;
        } else if (isPrior) {
          priorPiggy += tx.amount;
        }
      }
    }

    return CycleSpendingSummary(
      priorDaysDailyExpenses: priorDaily,
      priorDaysPiggyDrops: priorPiggy,
      todayDailyExpenses: todayDaily,
      todayPiggyDrops: todayPiggy,
    );
  }
}
