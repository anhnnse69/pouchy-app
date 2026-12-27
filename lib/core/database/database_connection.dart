import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db_key_store.dart';

/// Opens a file-backed SQLite database encrypted with SQLite3MultipleCiphers
/// (`PRAGMA key`) and foreign keys enabled (PRD H-08).
QueryExecutor openEncryptedDatabaseFile(File file, String hexKey) {
  if (hexKey.length != 64 || !RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(hexKey)) {
    throw ArgumentError.value(
      hexKey,
      'hexKey',
      'Must be a 64-character hex-encoded 256-bit key',
    );
  }

  return NativeDatabase(
    file,
    setup: (rawDb) {
      // Apply encryption key before any table read/write.
      rawDb.execute("PRAGMA key = \"x'$hexKey'\";");
      rawDb.execute('PRAGMA foreign_keys = ON;');
    },
  );
}

/// Opens the production encrypted `pouchy.db` inside the app documents folder.
// coverage:ignore-start
LazyDatabase openProductionDatabase(DbKeyStore keyStore) {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'pouchy.db'));
    final key = await keyStore.getOrCreateKey();
    return openEncryptedDatabaseFile(file, key);
  });
}

// coverage:ignore-end
