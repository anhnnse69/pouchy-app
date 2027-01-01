import 'dart:convert';

import '../database/app_database.dart';
import 'backup_models.dart';

/// Serializes and atomically restores all 13 Pouchy database tables as portable
/// JSON snapshots (independent of SQLite binary layout or device `db_key`).
final class DatabaseSnapshotCodec {
  const DatabaseSnapshotCodec();

  static const String formatId = 'pouchy_snapshot';
  static const int currentFormatVersion = 1;

  /// Exports the entire [db] contents into a portable JSON string.
  Future<String> exportSnapshotJson(AppDatabase db, {DateTime? now}) async {
    final exportedAt = (now ?? DateTime.now()).toUtc();
    final tables = <String, List<Map<String, dynamic>>>{
      'app_settings': (await db.select(db.appSettings).get())
          .map((r) => r.toJson())
          .toList(),
      'wallets': (await db.select(db.wallets).get())
          .map((r) => r.toJson())
          .toList(),
      'savings_jars': (await db.select(db.savingsJars).get())
          .map((r) => r.toJson())
          .toList(),
      'categories': (await db.select(db.categories).get())
          .map((r) => r.toJson())
          .toList(),
      'budget_periods': (await db.select(db.budgetPeriods).get())
          .map((r) => r.toJson())
          .toList(),
      'category_budgets': (await db.select(db.categoryBudgets).get())
          .map((r) => r.toJson())
          .toList(),
      'balance_checkpoints': (await db.select(db.balanceCheckpoints).get())
          .map((r) => r.toJson())
          .toList(),
      'subscriptions': (await db.select(db.subscriptions).get())
          .map((r) => r.toJson())
          .toList(),
      'subscription_price_history':
          (await db.select(db.subscriptionPriceHistory).get())
              .map((r) => r.toJson())
              .toList(),
      'subscription_occurrences':
          (await db.select(db.subscriptionOccurrences).get())
              .map((r) => r.toJson())
              .toList(),
      'quick_presets': (await db.select(db.quickPresets).get())
          .map((r) => r.toJson())
          .toList(),
      'transactions': (await db.select(db.transactions).get())
          .map((r) => r.toJson())
          .toList(),
      'nlp_keyword_rules': (await db.select(db.nlpKeywordRules).get())
          .map((r) => r.toJson())
          .toList(),
    };

    final payload = <String, Object>{
      'format': formatId,
      'format_version': currentFormatVersion,
      'schema_version': db.schemaVersion,
      'exported_at': exportedAt.toIso8601String(),
      'tables': tables,
    };
    return jsonEncode(payload);
  }

  /// Pre-validates [jsonString] in memory, then replaces all rows in [db]
  /// inside a single atomic SQLite transaction (crash-safe rollback).
  Future<BackupSummary> importSnapshotJson(
    AppDatabase db,
    String jsonString,
  ) async {
    final Map<String, dynamic> root = _decodeRoot(jsonString);

    if (root['format'] != formatId) {
      throw const BackupException(
        BackupErrorCode.invalidFormat,
        'JSON file is not a valid Pouchy snapshot.',
      );
    }

    final formatVersion = root['format_version'];
    final schemaVersion = root['schema_version'];
    if (formatVersion is! int ||
        formatVersion > currentFormatVersion ||
        schemaVersion is! int ||
        schemaVersion > db.schemaVersion) {
      throw BackupException(
        BackupErrorCode.unsupportedVersion,
        'Unsupported backup version (format=$formatVersion, schema=$schemaVersion).',
      );
    }

    final exportedAtRaw = root['exported_at'];
    final exportedAt = exportedAtRaw is String
        ? DateTime.tryParse(exportedAtRaw)
        : null;
    if (exportedAt == null) {
      throw const BackupException(
        BackupErrorCode.invalidFormat,
        'Invalid or missing exported_at timestamp.',
      );
    }

    final tablesRaw = root['tables'];
    if (tablesRaw is! Map<String, dynamic>) {
      throw const BackupException(
        BackupErrorCode.invalidFormat,
        'Missing tables object in snapshot.',
      );
    }

    // Parse all 13 tables in memory BEFORE touching the live database.
    final parsed = _parseAllTables(tablesRaw);

    await db.transaction(() async {
      // 1. Delete in reverse foreign-key dependency order.
      await db.delete(db.nlpKeywordRules).go();
      await db.delete(db.transactions).go();
      await db.delete(db.quickPresets).go();
      await db.delete(db.subscriptionOccurrences).go();
      await db.delete(db.subscriptionPriceHistory).go();
      await db.delete(db.subscriptions).go();
      await db.delete(db.balanceCheckpoints).go();
      await db.delete(db.categoryBudgets).go();
      await db.delete(db.budgetPeriods).go();
      await db.delete(db.categories).go();
      await db.delete(db.savingsJars).go();
      await db.delete(db.wallets).go();
      await db.delete(db.appSettings).go();

      // 2. Insert in forward foreign-key dependency order.
      await db.batch((b) {
        b.insertAll(db.appSettings, parsed.appSettings);
        b.insertAll(db.wallets, parsed.wallets);
        b.insertAll(db.savingsJars, parsed.savingsJars);
        b.insertAll(db.categories, parsed.categories);
        b.insertAll(db.budgetPeriods, parsed.budgetPeriods);
        b.insertAll(db.categoryBudgets, parsed.categoryBudgets);
        b.insertAll(db.balanceCheckpoints, parsed.balanceCheckpoints);
        b.insertAll(db.subscriptions, parsed.subscriptions);
        b.insertAll(
          db.subscriptionPriceHistory,
          parsed.subscriptionPriceHistory,
        );
        b.insertAll(db.subscriptionOccurrences, parsed.subscriptionOccurrences);
        b.insertAll(db.quickPresets, parsed.quickPresets);
        b.insertAll(db.transactions, parsed.transactions);
        b.insertAll(db.nlpKeywordRules, parsed.nlpKeywordRules);
      });
    });

    return BackupSummary(
      walletCount: parsed.wallets.where((w) => w.deletedAt == null).length,
      jarCount: parsed.savingsJars.where((j) => j.deletedAt == null).length,
      transactionCount: parsed.transactions
          .where((t) => t.deletedAt == null)
          .length,
      subscriptionCount: parsed.subscriptions
          .where((s) => s.deletedAt == null)
          .length,
      exportedAt: exportedAt,
    );
  }

  Map<String, dynamic> _decodeRoot(String jsonString) {
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is Map<String, dynamic>) return decoded;
    } on Object {
      // Handled below.
    }
    throw const BackupException(
      BackupErrorCode.invalidFormat,
      'Backup content is not a valid JSON object.',
    );
  }

  _ParsedSnapshot _parseAllTables(Map<String, dynamic> tables) {
    try {
      return _ParsedSnapshot(
        appSettings: _parseList(tables, 'app_settings', AppSetting.fromJson),
        wallets: _parseList(tables, 'wallets', Wallet.fromJson),
        savingsJars: _parseList(tables, 'savings_jars', SavingsJar.fromJson),
        categories: _parseList(tables, 'categories', Category.fromJson),
        budgetPeriods: _parseList(
          tables,
          'budget_periods',
          BudgetPeriod.fromJson,
        ),
        categoryBudgets: _parseList(
          tables,
          'category_budgets',
          CategoryBudget.fromJson,
        ),
        balanceCheckpoints: _parseList(
          tables,
          'balance_checkpoints',
          BalanceCheckpoint.fromJson,
        ),
        subscriptions: _parseList(
          tables,
          'subscriptions',
          Subscription.fromJson,
        ),
        subscriptionPriceHistory: _parseList(
          tables,
          'subscription_price_history',
          SubscriptionPriceHistoryData.fromJson,
        ),
        subscriptionOccurrences: _parseList(
          tables,
          'subscription_occurrences',
          SubscriptionOccurrence.fromJson,
        ),
        quickPresets: _parseList(tables, 'quick_presets', QuickPreset.fromJson),
        transactions: _parseList(tables, 'transactions', Transaction.fromJson),
        nlpKeywordRules: _parseList(
          tables,
          'nlp_keyword_rules',
          NlpKeywordRule.fromJson,
        ),
      );
    } on Object catch (e) {
      throw BackupException(
        BackupErrorCode.invalidFormat,
        'Failed to parse snapshot table rows: $e',
      );
    }
  }

  List<T> _parseList<T>(
    Map<String, dynamic> tables,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = tables[key];
    if (raw == null) return const [];
    return (raw as List<dynamic>)
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

final class _ParsedSnapshot {
  const _ParsedSnapshot({
    required this.appSettings,
    required this.wallets,
    required this.savingsJars,
    required this.categories,
    required this.budgetPeriods,
    required this.categoryBudgets,
    required this.balanceCheckpoints,
    required this.subscriptions,
    required this.subscriptionPriceHistory,
    required this.subscriptionOccurrences,
    required this.quickPresets,
    required this.transactions,
    required this.nlpKeywordRules,
  });

  final List<AppSetting> appSettings;
  final List<Wallet> wallets;
  final List<SavingsJar> savingsJars;
  final List<Category> categories;
  final List<BudgetPeriod> budgetPeriods;
  final List<CategoryBudget> categoryBudgets;
  final List<BalanceCheckpoint> balanceCheckpoints;
  final List<Subscription> subscriptions;
  final List<SubscriptionPriceHistoryData> subscriptionPriceHistory;
  final List<SubscriptionOccurrence> subscriptionOccurrences;
  final List<QuickPreset> quickPresets;
  final List<Transaction> transactions;
  final List<NlpKeywordRule> nlpKeywordRules;
}
