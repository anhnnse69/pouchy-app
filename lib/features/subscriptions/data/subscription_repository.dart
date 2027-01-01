import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/local_date.dart';
import '../../budgets/domain/budget_period_calculator.dart';
import '../domain/subscription_schedule.dart';

/// Fixed expense totals feeding [DailySafeToSpendCalculator] (PRD H-01, H-06).
final class CycleFixedExpensesSummary {
  const CycleFixedExpensesSummary({
    required this.fullCycleFixedExpenses,
    required this.postedFixedExpenses,
  });

  /// Non-skipped `expense` occurrences in the cycle + overdue `pending` from
  /// prior cycles (actual posted amount if `posted`, expected if `pending`).
  final int fullCycleFixedExpenses;

  /// Subset of [fullCycleFixedExpenses] already posted to the ledger.
  final int postedFixedExpenses;
}

/// Manages recurring subscriptions, deterministic occurrence backfill,
/// confirm/skip posting, and cycle fixed-expense aggregation (PRD H-06).
final class SubscriptionRepository {
  const SubscriptionRepository(this._db);

  final AppDatabase _db;

  /// Creates an active subscription and its initial price history row.
  Future<void> addSubscription({
    required String id,
    required String name,
    required String type,
    required int currentAmount,
    required String walletId,
    String? categoryId,
    String? jarId,
    String billingCycle = 'monthly',
    int intervalValue = 1,
    int? billingDay,
    String? trialEndsAt,
    String remindDaysBefore = '3,1',
    String executionMode = 'prompt_confirm',
    required LocalDate effectiveFrom,
    int? nowEpochMs,
  }) async {
    if (currentAmount <= 0) {
      throw ArgumentError.value(currentAmount, 'currentAmount', 'Must be > 0');
    }
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db
          .into(_db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              id: id,
              name: name,
              type: type,
              currentAmount: currentAmount,
              walletId: walletId,
              categoryId: Value(categoryId),
              jarId: Value(jarId),
              billingCycle: billingCycle,
              intervalValue: Value(intervalValue),
              billingDay: Value(billingDay ?? effectiveFrom.day),
              trialEndsAt: Value(trialEndsAt),
              remindDaysBefore: Value(remindDaysBefore),
              executionMode: executionMode,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db
          .into(_db.subscriptionPriceHistory)
          .insert(
            SubscriptionPriceHistoryCompanion.insert(
              id: 'sph_${id}_init',
              subscriptionId: id,
              newAmount: currentAmount,
              effectiveFrom: effectiveFrom.toIsoString(),
              createdAt: now,
            ),
          );
    });
  }

  /// Records a price change effective from [effectiveFrom] and updates the
  /// subscription's `currentAmount` without rewriting past posted occurrences.
  Future<void> recordPriceChange({
    required String historyId,
    required String subscriptionId,
    required int newAmount,
    required LocalDate effectiveFrom,
    String note = '',
    int? nowEpochMs,
  }) async {
    if (newAmount <= 0) {
      throw ArgumentError.value(newAmount, 'newAmount', 'Must be > 0');
    }
    final sub =
        await (_db.select(
              _db.subscriptions,
            )..where((t) => t.id.equals(subscriptionId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (sub == null) {
      throw ArgumentError.value(
        subscriptionId,
        'subscriptionId',
        'Subscription not found',
      );
    }

    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db
          .into(_db.subscriptionPriceHistory)
          .insert(
            SubscriptionPriceHistoryCompanion.insert(
              id: historyId,
              subscriptionId: subscriptionId,
              oldAmount: Value(sub.currentAmount),
              newAmount: newAmount,
              effectiveFrom: effectiveFrom.toIsoString(),
              note: Value(note),
              createdAt: now,
            ),
          );
      await (_db.update(
        _db.subscriptions,
      )..where((t) => t.id.equals(subscriptionId))).write(
        SubscriptionsCompanion(
          currentAmount: Value(newAmount),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Backfills missing `subscription_occurrences` for all active subscriptions
  /// up to [upToDate] (typically the active cycle's `endDate`).
  ///
  /// Auto-posts occurrences with `executionMode == 'auto_post'` whose
  /// `dueDate <= today`. Returns the number of newly created occurrences.
  Future<int> backfillOccurrences({
    required LocalDate today,
    required LocalDate upToDate,
    int? nowEpochMs,
  }) async {
    final activeSubs = await (_db.select(
      _db.subscriptions,
    )..where((t) => t.status.equals('active') & t.deletedAt.isNull())).get();
    if (activeSubs.isEmpty) return 0;

    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    var insertedCount = 0;

    for (final sub in activeSubs) {
      final history = await (_db.select(
        _db.subscriptionPriceHistory,
      )..where((t) => t.subscriptionId.equals(sub.id))).get();

      final startDate = _resolveStartDate(sub, history);
      final dueDates = SubscriptionSchedule.generateDueDates(
        subscription: sub,
        fromDate: startDate,
        upToDate: upToDate,
      );

      for (final due in dueDates) {
        final occId = SubscriptionSchedule.occurrenceId(sub.id, due);
        final existing = await (_db.select(
          _db.subscriptionOccurrences,
        )..where((t) => t.id.equals(occId))).getSingleOrNull();
        if (existing != null) continue;

        final expected = SubscriptionSchedule.resolveExpectedAmount(
          defaultAmount: sub.currentAmount,
          priceHistory: history,
          dueDate: due,
        );

        await _db
            .into(_db.subscriptionOccurrences)
            .insert(
              SubscriptionOccurrencesCompanion.insert(
                id: occId,
                subscriptionId: sub.id,
                dueDate: due.toIsoString(),
                expectedAmount: expected,
                createdAt: now,
                updatedAt: now,
              ),
            );
        insertedCount++;

        if (sub.executionMode == 'auto_post' && due.compareTo(today) <= 0) {
          await confirmOccurrence(occurrenceId: occId, nowEpochMs: now);
        }
      }
    }

    return insertedCount;
  }

  /// Marks a `pending` occurrence as `posted` and inserts its ledger
  /// transaction atomically (PRD H-06).
  Future<String> confirmOccurrence({
    required String occurrenceId,
    int? actualAmount,
    int? occurredAtMs,
    int? nowEpochMs,
  }) async {
    final occ =
        await (_db.select(_db.subscriptionOccurrences)
              ..where((t) => t.id.equals(occurrenceId) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (occ == null) {
      throw ArgumentError.value(
        occurrenceId,
        'occurrenceId',
        'Occurrence not found',
      );
    }
    if (occ.status != 'pending') {
      throw StateError('Occurrence $occurrenceId is already ${occ.status}');
    }

    final sub = await (_db.select(
      _db.subscriptions,
    )..where((t) => t.id.equals(occ.subscriptionId))).getSingle();

    final amount = actualAmount ?? occ.expectedAmount;
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'actualAmount', 'Must be > 0');
    }

    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    final due = LocalDate.parse(occ.dueDate);
    final txOccurredAt =
        occurredAtMs ??
        DateTime(
          due.year,
          due.month,
          due.day,
          9,
        ).toUtc().millisecondsSinceEpoch;
    final txId = 'tx_$occurrenceId';

    await _db.transaction(() async {
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: txId,
              type: sub.type,
              amount: amount,
              currencyCode: Value(sub.currencyCode),
              walletId: sub.walletId,
              categoryId: Value(sub.categoryId),
              jarId: Value(sub.jarId),
              subscriptionOccurrenceId: Value(occurrenceId),
              note: Value(sub.name),
              occurredAt: txOccurredAt,
              entryMode: const Value('subscription'),
              inputSource: const Value('manual'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await (_db.update(
        _db.subscriptionOccurrences,
      )..where((t) => t.id.equals(occurrenceId))).write(
        SubscriptionOccurrencesCompanion(
          status: const Value('posted'),
          transactionId: Value(txId),
          updatedAt: Value(now),
        ),
      );
    });

    return txId;
  }

  /// Marks a `pending` occurrence as `skipped` so it no longer reserves budget.
  Future<void> skipOccurrence(String occurrenceId, {int? nowEpochMs}) async {
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await (_db.update(
      _db.subscriptionOccurrences,
    )..where((t) => t.id.equals(occurrenceId) & t.deletedAt.isNull())).write(
      SubscriptionOccurrencesCompanion(
        status: const Value('skipped'),
        updatedAt: Value(now),
      ),
    );
  }

  /// Aggregates fixed `expense` occurrences for [cycleRange] per PRD H-01/H-06:
  /// - Includes non-skipped occurrences with `due_date` in `[startDate, endDate]`
  /// - Includes overdue `pending` occurrences with `due_date < startDate`
  /// - Uses actual posted `tx.amount` for `posted`, `expectedAmount` for `pending`.
  Future<CycleFixedExpensesSummary> getCycleFixedExpenses(
    BudgetCycleRange cycleRange,
  ) async {
    final startIso = cycleRange.startDate.toIsoString();
    final endIso = cycleRange.endDate.toIsoString();

    final rows = await _db
        .customSelect(
          '''
          SELECT
            o.status AS status,
            o.expected_amount AS expected_amount,
            t.amount AS actual_amount
          FROM subscription_occurrences o
          INNER JOIN subscriptions s
            ON s.id = o.subscription_id AND s.deleted_at IS NULL
          LEFT JOIN transactions t
            ON t.id = o.transaction_id AND t.deleted_at IS NULL
          WHERE o.deleted_at IS NULL
            AND s.type = 'expense'
            AND o.status != 'skipped'
            AND (
              (o.due_date >= ? AND o.due_date <= ?)
              OR (o.status = 'pending' AND o.due_date < ?)
            )
          ''',
          variables: [
            Variable.withString(startIso),
            Variable.withString(endIso),
            Variable.withString(startIso),
          ],
          readsFrom: {
            _db.subscriptionOccurrences,
            _db.subscriptions,
            _db.transactions,
          },
        )
        .get();

    var fullCycle = 0;
    var posted = 0;
    for (final row in rows) {
      final status = row.read<String>('status');
      final expected = row.read<int>('expected_amount');
      final actual = row.readNullable<int>('actual_amount');
      if (status == 'posted' && actual != null) {
        fullCycle += actual;
        posted += actual;
      } else {
        fullCycle += expected;
      }
    }

    return CycleFixedExpensesSummary(
      fullCycleFixedExpenses: fullCycle,
      postedFixedExpenses: posted,
    );
  }

  /// Streams active subscriptions ordered by creation time.
  Stream<List<Subscription>> watchActiveSubscriptions() {
    final query = _db.select(_db.subscriptions)
      ..where((t) => t.deletedAt.isNull() & t.status.equals('active'))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query.watch();
  }

  /// Streams pending occurrences due on or before [upToDate] ordered by due date.
  Stream<List<SubscriptionOccurrence>> watchPendingOccurrences(
    LocalDate upToDate,
  ) {
    final iso = upToDate.toIsoString();
    final query = _db.select(_db.subscriptionOccurrences)
      ..where(
        (t) =>
            t.deletedAt.isNull() &
            t.status.equals('pending') &
            t.dueDate.isSmallerOrEqualValue(iso),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch();
  }

  LocalDate _resolveStartDate(
    Subscription sub,
    List<SubscriptionPriceHistoryData> history,
  ) {
    if (history.isNotEmpty) {
      final earliest = history
          .map((h) => h.effectiveFrom)
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
      return LocalDate.parse(earliest);
    }
    return LocalDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(sub.createdAt, isUtc: true).toLocal(),
    );
  }
}
