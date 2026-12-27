import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction for retrieving or provisioning the 256-bit local DB encryption key.
abstract interface class DbKeyStore {
  /// Returns the existing 64-char hex key, or generates and persists a new one.
  Future<String> getOrCreateKey();

  /// Returns the stored key if present, or `null` (used to detect missing-key
  /// recovery scenarios when a DB file exists without its device key — PRD H-10).
  Future<String?> readKey();
}

/// Generates a cryptographically secure 256-bit (64 hex chars) key.
String generateHexKey256([Random? random]) {
  final rng = random ?? Random.secure();
  final buffer = StringBuffer();
  for (var i = 0; i < 32; i++) {
    buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// Persists the database key in OS secure storage (Android Keystore / iOS Keychain)
/// with device-only accessibility so OS cloud backups never copy the key (PRD H-10).
// coverage:ignore-start
final class SecureDbKeyStore implements DbKeyStore {
  SecureDbKeyStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const _keyName = 'pouchy_db_key_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> readKey() => _storage.read(key: _keyName);

  @override
  Future<String> getOrCreateKey() async {
    final existing = await readKey();
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final fresh = generateHexKey256();
    await _storage.write(key: _keyName, value: fresh);
    return fresh;
  }
}

// coverage:ignore-end
