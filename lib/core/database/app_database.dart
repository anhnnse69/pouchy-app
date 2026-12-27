import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Ledger-derived balance snapshot for a single wallet (PRD H-03).
///
/// Invariant: [realBalance] == [availableBalance] + [reservedInJars].
final class WalletBalance {
  const WalletBalance({
    required this.walletId,
    required this.realBalance,
    required this.reservedInJars,
  });

  final String walletId;
  final int realBalance;
  final int reservedInJars;

  int get availableBalance => realBalance - reservedInJars;
}

/// Ledger-derived balance snapshot for a savings jar (PRD H-03).
final class JarBalance {
  const JarBalance({required this.jarId, required this.currentAmount});

  final String jarId;
  final int currentAmount;
}

/// Encrypted local SQLite database (Drift + SQLite3MultipleCiphers).
@DriftDatabase(
  tables: [
    AppSettings,
    Wallets,
    SavingsJars,
    Categories,
    BudgetPeriods,
    CategoryBudgets,
    BalanceCheckpoints,
    Subscriptions,
    SubscriptionPriceHistory,
    SubscriptionOccurrences,
    QuickPresets,
    Transactions,
    NlpKeywordRules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  Future<void> _createIndexes() async {
    const statements = [
      // Partial unique indexes ignoring soft-deleted rows (PRD H-06, H-07)
      'CREATE UNIQUE INDEX uq_budget_period_start '
          'ON budget_periods(start_date) WHERE deleted_at IS NULL;',
      'CREATE UNIQUE INDEX uq_category_budget_period '
          'ON category_budgets(budget_period_id, category_id) '
          'WHERE deleted_at IS NULL;',
      'CREATE UNIQUE INDEX uq_sub_occurrence_due '
          'ON subscription_occurrences(subscription_id, due_date) '
          'WHERE deleted_at IS NULL;',
      // Performance indexes
      'CREATE INDEX idx_tx_occurred_at '
          'ON transactions(occurred_at DESC) WHERE deleted_at IS NULL;',
      'CREATE INDEX idx_tx_wallet_id '
          'ON transactions(wallet_id) WHERE deleted_at IS NULL;',
      'CREATE INDEX idx_tx_category_id '
          'ON transactions(category_id) WHERE deleted_at IS NULL;',
      'CREATE INDEX idx_tx_jar_id '
          'ON transactions(jar_id) WHERE deleted_at IS NULL;',
      'CREATE INDEX idx_tx_checkpoint_id '
          'ON transactions(checkpoint_id) WHERE deleted_at IS NULL;',
      'CREATE INDEX idx_sub_occ_status_due '
          'ON subscription_occurrences(status, due_date) '
          'WHERE deleted_at IS NULL;',
      'CREATE INDEX idx_sub_price_history_sub '
          'ON subscription_price_history(subscription_id, effective_from DESC);',
      'CREATE INDEX idx_nlp_keyword ON nlp_keyword_rules(keyword);',
    ];

    for (final sql in statements) {
      await customStatement(sql);
    }
  }

  /// Derives `realBalance`, `reservedInJars`, and `availableBalance` for every
  /// active wallet directly from the transaction ledger (PRD H-03).
  Future<List<WalletBalance>> getWalletBalances() async {
    final rows = await customSelect(
      '''
      SELECT
        w.id AS wallet_id,
        w.initial_balance + COALESCE(SUM(
          CASE
            WHEN t.wallet_id = w.id AND t.type IN ('income', 'adjust_in') THEN t.amount
            WHEN t.wallet_id = w.id AND t.type IN ('expense', 'transfer', 'adjust_out') THEN -t.amount
            WHEN t.to_wallet_id = w.id AND t.type = 'transfer' THEN t.amount
            ELSE 0
          END
        ), 0) AS real_balance,
        COALESCE(SUM(
          CASE
            WHEN t.wallet_id = w.id AND t.type = 'jar_deposit' THEN t.amount
            WHEN t.wallet_id = w.id AND t.type = 'jar_withdraw' THEN -t.amount
            ELSE 0
          END
        ), 0) AS reserved_in_jars
      FROM wallets w
      LEFT JOIN transactions t
        ON (t.wallet_id = w.id OR t.to_wallet_id = w.id) AND t.deleted_at IS NULL
      WHERE w.deleted_at IS NULL
      GROUP BY w.id
      ORDER BY w.sort_order ASC, w.created_at ASC
      ''',
      readsFrom: {wallets, transactions},
    ).get();

    return rows
        .map(
          (row) => WalletBalance(
            walletId: row.read<String>('wallet_id'),
            realBalance: row.read<int>('real_balance'),
            reservedInJars: row.read<int>('reserved_in_jars'),
          ),
        )
        .toList();
  }

  /// Derives each active savings jar's current balance from the ledger (PRD H-03).
  Future<List<JarBalance>> getJarBalances() async {
    final rows = await customSelect(
      '''
      SELECT
        j.id AS jar_id,
        COALESCE(SUM(
          CASE
            WHEN t.type = 'jar_deposit' THEN t.amount
            WHEN t.type = 'jar_withdraw' THEN -t.amount
            ELSE 0
          END
        ), 0) AS current_amount
      FROM savings_jars j
      LEFT JOIN transactions t
        ON t.jar_id = j.id AND t.deleted_at IS NULL
      WHERE j.deleted_at IS NULL
      GROUP BY j.id
      ORDER BY j.created_at ASC
      ''',
      readsFrom: {savingsJars, transactions},
    ).get();

    return rows
        .map(
          (row) => JarBalance(
            jarId: row.read<String>('jar_id'),
            currentAmount: row.read<int>('current_amount'),
          ),
        )
        .toList();
  }
}
