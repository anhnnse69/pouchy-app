import 'dart:io';

import '../database/app_database.dart';
import 'backup_models.dart';
import 'csv_exporter.dart';
import 'database_snapshot_codec.dart';
import 'pouchy_crypto_envelope.dart';

/// Cross-OS portable backup & export orchestrator (PRD Section 2.1, H-10).
///
/// Supports:
/// - Password-encrypted `.pouchy` files (JSON + Gzip + PBKDF2 + AES-256-GCM)
/// - Plain JSON snapshots (unencrypted, with UI warning)
/// - UTF-8 BOM CSV transaction exports (Excel/Sheets compatible)
final class LocalFileBackupService {
  LocalFileBackupService(
    this._db, {
    PouchyCryptoEnvelope? envelope,
    DatabaseSnapshotCodec? snapshotCodec,
    CsvExporter? csvExporter,
  }) : _envelope = envelope ?? PouchyCryptoEnvelope(),
       _snapshotCodec = snapshotCodec ?? const DatabaseSnapshotCodec(),
       _csvExporter = csvExporter ?? const CsvExporter();

  static const String lastBackupAtKey = 'last_backup_at';

  final AppDatabase _db;
  final PouchyCryptoEnvelope _envelope;
  final DatabaseSnapshotCodec _snapshotCodec;
  final CsvExporter _csvExporter;

  /// Exports all database tables into a password-encrypted `.pouchy` file.
  Future<File> exportEncryptedPouchy({
    required File destination,
    required String password,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final jsonPayload = await _snapshotCodec.exportSnapshotJson(
      _db,
      now: timestamp,
    );
    final bytes = await _envelope.seal(
      jsonPayload: jsonPayload,
      password: password,
    );
    await destination.writeAsBytes(bytes, flush: true);
    await _recordLastBackupAt(timestamp);
    return destination;
  }

  /// Decrypts, verifies, and atomically restores a `.pouchy` backup file.
  Future<BackupSummary> importEncryptedPouchy({
    required File source,
    required String password,
  }) async {
    if (!await source.exists()) {
      throw const BackupException(
        BackupErrorCode.fileNotFound,
        'Selected backup file does not exist.',
      );
    }
    final bytes = await source.readAsBytes();
    final jsonPayload = await _envelope.open(
      envelopeBytes: bytes,
      password: password,
    );
    return _snapshotCodec.importSnapshotJson(_db, jsonPayload);
  }

  /// Exports all database tables as an unencrypted plain JSON snapshot.
  Future<File> exportPlainJson({
    required File destination,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final jsonPayload = await _snapshotCodec.exportSnapshotJson(
      _db,
      now: timestamp,
    );
    await destination.writeAsString(jsonPayload, flush: true);
    await _recordLastBackupAt(timestamp);
    return destination;
  }

  /// Pre-validates and atomically restores an unencrypted JSON snapshot.
  Future<BackupSummary> importPlainJson({required File source}) async {
    if (!await source.exists()) {
      throw const BackupException(
        BackupErrorCode.fileNotFound,
        'Selected JSON backup file does not exist.',
      );
    }
    final jsonPayload = await source.readAsString();
    return _snapshotCodec.importSnapshotJson(_db, jsonPayload);
  }

  /// Exports all active transactions as a UTF-8 BOM CSV file.
  Future<File> exportCsv({required File destination}) async {
    final csv = await _csvExporter.exportTransactionsCsv(_db);
    await destination.writeAsString(csv, flush: true);
    return destination;
  }

  /// Returns the UTC timestamp of the most recent `.pouchy` or JSON export.
  Future<DateTime?> getLastBackupAt() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((t) => t.key.equals(lastBackupAtKey))).getSingleOrNull();
    if (row == null) return null;
    final ms = int.tryParse(row.value);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  Future<void> _recordLastBackupAt(DateTime timestamp) {
    final ms = timestamp.millisecondsSinceEpoch;
    return _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: lastBackupAtKey,
            value: ms.toString(),
            updatedAt: ms,
          ),
        );
  }
}
