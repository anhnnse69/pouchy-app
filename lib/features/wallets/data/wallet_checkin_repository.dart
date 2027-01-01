import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../onboarding/domain/starter_template.dart';
import '../domain/wallet_checkin_plan.dart';

/// Current check-in state for a specific wallet.
final class WalletCheckinContext {
  const WalletCheckinContext({
    required this.walletId,
    required this.ledgerRealBalance,
    required this.lastCheckpointDate,
  });

  final String walletId;
  final int ledgerRealBalance;
  final LocalDate? lastCheckpointDate;

  bool get isFirstCheckin => lastCheckpointDate == null;
}

/// Result returned after persisting a balance check-in atomically.
final class WalletCheckinResult {
  const WalletCheckinResult({
    required this.checkpointId,
    required this.createdTransactionIds,
  });

  final String checkpointId;
  final List<String> createdTransactionIds;
}

/// Persists per-wallet Balance Check-ins (`balance_checkpoints` + reconciling
/// ledger transactions) atomically (PRD H-05).
final class WalletCheckinRepository {
  const WalletCheckinRepository(this._db);

  final AppDatabase _db;

  /// Fetches the wallet's current ledger-derived `realBalance` and most recent
  /// check-in date (if any).
  Future<WalletCheckinContext> getContext(String walletId) async {
    final balances = await _db.getWalletBalances();
    final match = balances.where((b) => b.walletId == walletId).firstOrNull;
    if (match == null) {
      throw ArgumentError.value(walletId, 'walletId', 'Wallet not found');
    }

    final latestCheckpoint =
        await (_db.select(_db.balanceCheckpoints)
              ..where((t) => t.walletId.equals(walletId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.checkedAt)])
              ..limit(1))
            .getSingleOrNull();

    final lastDate = latestCheckpoint == null
        ? null
        : LocalDate.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(
              latestCheckpoint.checkedAt,
              isUtc: true,
            ).toLocal(),
          );

    return WalletCheckinContext(
      walletId: walletId,
      ledgerRealBalance: match.realBalance,
      lastCheckpointDate: lastDate,
    );
  }

  /// Applies a planned wallet balance check-in inside a single DB transaction.
  Future<WalletCheckinResult> applyCheckin({
    required String checkpointId,
    required String walletId,
    required WalletCheckinPlan plan,
    required CheckinResolution resolution,
    required LocalDate today,
    String note = '',
    int? nowEpochMs,
  }) async {
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    final createdTxIds = <String>[];

    await _db.transaction(() async {
      await _db
          .into(_db.balanceCheckpoints)
          .insert(
            BalanceCheckpointsCompanion.insert(
              id: checkpointId,
              walletId: walletId,
              checkedAt: now,
              ledgerRealBalance: plan.ledgerRealBalance,
              reportedBalance: plan.reportedBalance,
              note: Value(note),
              createdAt: now,
              updatedAt: now,
            ),
          );

      if (plan.diff == 0 || resolution == CheckinResolution.none) {
        return;
      }

      switch (resolution) {
        case CheckinResolution.none:
          break;
        case CheckinResolution.adjustOnly:
          final txId = 'tx_${checkpointId}_adj';
          createdTxIds.add(txId);
          await _db
              .into(_db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  id: txId,
                  type: plan.diff > 0 ? 'adjust_out' : 'adjust_in',
                  amount: plan.diff.abs(),
                  walletId: walletId,
                  checkpointId: Value(checkpointId),
                  note: Value(note),
                  occurredAt: now,
                  entryMode: const Value('adjustment'),
                  inputSource: const Value('checkin'),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        case CheckinResolution.forgottenIncome:
          if (plan.diff >= 0) {
            throw ArgumentError(
              'forgottenIncome requires negative diff (reported > ledger)',
            );
          }
          final txId = 'tx_${checkpointId}_inc';
          createdTxIds.add(txId);
          await _db
              .into(_db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  id: txId,
                  type: 'income',
                  amount: -plan.diff,
                  walletId: walletId,
                  checkpointId: Value(checkpointId),
                  note: Value(note),
                  occurredAt: now,
                  entryMode: const Value('itemized'),
                  inputSource: const Value('checkin'),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        case CheckinResolution.bundledExpense:
          if (plan.diff <= 0) {
            throw ArgumentError(
              'bundledExpense requires positive diff (ledger > reported)',
            );
          }
          final slices = plan.bundleSlices.isEmpty
              ? [CheckinBundleSlice(date: today, amount: plan.diff)]
              : plan.bundleSlices;

          for (var i = 0; i < slices.length; i++) {
            final slice = slices[i];
            final txId = 'tx_${checkpointId}_b$i';
            createdTxIds.add(txId);
            final occurredAt = DateTime(
              slice.date.year,
              slice.date.month,
              slice.date.day,
              12,
            ).toUtc().millisecondsSinceEpoch;

            await _db
                .into(_db.transactions)
                .insert(
                  TransactionsCompanion.insert(
                    id: txId,
                    type: 'expense',
                    amount: slice.amount,
                    walletId: walletId,
                    categoryId: const Value(StarterTemplates.bundledCategoryId),
                    checkpointId: Value(checkpointId),
                    note: Value(note),
                    occurredAt: occurredAt,
                    entryMode: const Value('reconciled_bundle'),
                    inputSource: const Value('checkin'),
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          }
      }
    });

    return WalletCheckinResult(
      checkpointId: checkpointId,
      createdTransactionIds: createdTxIds,
    );
  }

  /// Reduces (or soft-deletes if reduced to 0) a `reconciled_bundle` entry when
  /// the user logs a backdated expense that was already covered by that bundle
  /// (PRD H-05). Returns `true` if the bundle was modified.
  Future<bool> reduceBundleForBackdatedExpense({
    required String bundleTransactionId,
    required int expenseAmount,
    int? nowEpochMs,
  }) async {
    if (expenseAmount <= 0) {
      throw ArgumentError.value(expenseAmount, 'expenseAmount', 'Must be > 0');
    }
    final bundle =
        await (_db.select(_db.transactions)..where(
              (t) =>
                  t.id.equals(bundleTransactionId) &
                  t.entryMode.equals('reconciled_bundle') &
                  t.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (bundle == null) return false;

    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    final remaining = bundle.amount - expenseAmount;

    if (remaining <= 0) {
      await (_db.update(
        _db.transactions,
      )..where((t) => t.id.equals(bundleTransactionId))).write(
        TransactionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    } else {
      await (_db.update(
        _db.transactions,
      )..where((t) => t.id.equals(bundleTransactionId))).write(
        TransactionsCompanion(amount: Value(remaining), updatedAt: Value(now)),
      );
    }
    return true;
  }
}
