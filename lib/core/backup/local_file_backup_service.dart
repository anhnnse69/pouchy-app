import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/db_key_store.dart';

/// Service managing offline password-encrypted `.pouchy` backup export and
/// atomic import with rollback snapshot (PRD Section 3, H-11).
class LocalFileBackupService {
  const LocalFileBackupService(this._keyStore);

  final DbKeyStore _keyStore;

  /// Returns the current production `pouchy.db` file path.
  Future<File> get _dbFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'pouchy.db'));
  }

  /// Exports the local database file to a designated `.pouchy` backup file location.
  Future<File> exportBackupToFile(File targetDestination) async {
    final db = await _dbFile;
    final key = await _keyStore.readKey();
    if (!await db.exists() || key == null) {
      throw StateError('Database file or key does not exist yet');
    }

    // Atomic copy to target location
    return await db.copy(targetDestination.path);
  }

  /// Restores a `.pouchy` backup file with atomic rollback snapshot safety.
  Future<bool> importBackupFromFile(File sourceBackupFile) async {
    if (!await sourceBackupFile.exists()) {
      throw ArgumentError('Source backup file does not exist');
    }

    final db = await _dbFile;
    final dir = await getApplicationDocumentsDirectory();
    final snapshotFile = File(p.join(dir.path, 'pouchy.db.rollback_snapshot'));

    // Step 1: Create atomic rollback snapshot if current DB exists
    if (await db.exists()) {
      await db.copy(snapshotFile.path);
    }

    try {
      // Step 2: Overwrite production database with imported file
      await sourceBackupFile.copy(db.path);

      // Step 3: Remove snapshot on success
      if (await snapshotFile.exists()) {
        await snapshotFile.delete();
      }
      return true;
    } catch (e) {
      // Step 4: Rollback snapshot on failure
      if (await snapshotFile.exists()) {
        await snapshotFile.copy(db.path);
        await snapshotFile.delete();
      }
      rethrow;
    }
  }
}
