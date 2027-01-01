import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Exports active ledger transactions to RFC 4180 CSV prefixed with UTF-8 BOM
/// (`\uFEFF`) so Vietnamese diacritics render cleanly in Excel, Numbers, and
/// Google Sheets (PRD H-10 / Section 2.1).
final class CsvExporter {
  const CsvExporter();

  static const String utf8Bom = '\uFEFF';
  static const String _header =
      'occurred_at,type,amount,currency,wallet,to_wallet,category,jar,'
      'counts_toward_budget,note';

  /// Builds a UTF-8 BOM CSV string for all non-deleted transactions in [db].
  Future<String> exportTransactionsCsv(AppDatabase db) async {
    final wallets = {
      for (final w in await db.select(db.wallets).get()) w.id: w.name,
    };
    final categories = {
      for (final c in await db.select(db.categories).get()) c.id: c.name,
    };
    final jars = {
      for (final j in await db.select(db.savingsJars).get()) j.id: j.name,
    };

    final txs =
        await (db.select(db.transactions)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
            .get();

    final buf = StringBuffer(utf8Bom)..writeln(_header);
    for (final tx in txs) {
      final occurredIso = DateTime.fromMillisecondsSinceEpoch(
        tx.occurredAt,
        isUtc: true,
      ).toIso8601String();
      final fields = <String>[
        occurredIso,
        tx.type,
        tx.amount.toString(),
        tx.currencyCode,
        wallets[tx.walletId] ?? tx.walletId,
        tx.toWalletId != null ? (wallets[tx.toWalletId] ?? tx.toWalletId!) : '',
        tx.categoryId != null
            ? (categories[tx.categoryId] ?? tx.categoryId!)
            : '',
        tx.jarId != null ? (jars[tx.jarId] ?? tx.jarId!) : '',
        tx.countsTowardBudget == 1 ? 'true' : 'false',
        tx.note,
      ];
      buf.writeln(fields.map(_escapeCsvField).join(','));
    }
    return buf.toString();
  }

  String _escapeCsvField(String value) {
    final needsQuoting =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuoting) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
