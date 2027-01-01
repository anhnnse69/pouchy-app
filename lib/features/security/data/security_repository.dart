import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/database/app_database.dart';
import '../domain/pin_hasher.dart';

/// Abstraction for secure key-value storage (Android Keystore / iOS Keychain).
abstract interface class SecurityKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Abstraction for OS biometric authentication (`local_auth`).
abstract interface class BiometricAuthenticator {
  Future<bool> isAvailable();
  Future<bool> authenticate(String localizedReason);
}

// coverage:ignore-start
/// Production [SecurityKeyValueStore] backed by `FlutterSecureStorage` with
/// device-only iOS Keychain accessibility (PRD H-10).
final class SecureStorageKeyValueStore implements SecurityKeyValueStore {
  SecureStorageKeyValueStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Production [BiometricAuthenticator] backed by `local_auth`.
final class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return supported && canCheck;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String localizedReason) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on Object {
      return false;
    }
  }
}

// coverage:ignore-end

/// Manages 6-digit PIN (PBKDF2-HMAC-SHA256), biometric unlock, and both
/// Forgot-PIN recovery flows (PRD H-10).
final class SecurityRepository {
  SecurityRepository({
    required SecurityKeyValueStore store,
    required BiometricAuthenticator biometrics,
    PinHasher? hasher,
  }) : _store = store,
       _biometrics = biometrics,
       _hasher = hasher ?? PinHasher();

  static const String pinRecordKey = 'pouchy_pin_record_v1';
  static const String biometricsEnabledKey = 'pouchy_biometrics_enabled_v1';

  final SecurityKeyValueStore _store;
  final BiometricAuthenticator _biometrics;
  final PinHasher _hasher;

  Future<bool> isPinEnabled() async {
    final raw = await _store.read(pinRecordKey);
    return PinRecord.tryParse(raw) != null;
  }

  Future<void> setPin(String pin) async {
    final record = await _hasher.hashPin(pin);
    await _store.write(pinRecordKey, record.toJsonString());
  }

  Future<bool> verifyPin(String pin) async {
    final raw = await _store.read(pinRecordKey);
    final record = PinRecord.tryParse(raw);
    if (record == null) return false;
    return _hasher.verifyPin(pin, record);
  }

  Future<void> disablePin() async {
    await _store.delete(pinRecordKey);
    await _store.delete(biometricsEnabledKey);
  }

  Future<bool> isBiometricsAvailable() => _biometrics.isAvailable();

  Future<bool> isBiometricsEnabled() async {
    final pinOn = await isPinEnabled();
    if (!pinOn) return false;
    return (await _store.read(biometricsEnabledKey)) == 'true';
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    if (enabled && !await isPinEnabled()) {
      throw StateError('Enable PIN before enabling biometric unlock.');
    }
    await _store.write(biometricsEnabledKey, enabled ? 'true' : 'false');
  }

  Future<bool> authenticateWithBiometrics(String localizedReason) async {
    if (!await isBiometricsEnabled()) return false;
    if (!await _biometrics.isAvailable()) return false;
    return _biometrics.authenticate(localizedReason);
  }

  /// Forgot-PIN Flow #1 (PRD H-10): if biometrics is enabled, verify identity
  /// via biometrics and replace the PIN with **zero data loss**.
  Future<bool> resetPinWithBiometrics({
    required String newPin,
    required String localizedReason,
  }) async {
    if (!PinHasher.isValidPin(newPin)) {
      throw ArgumentError.value(newPin, 'newPin', 'PIN must be 6 digits');
    }
    final ok = await authenticateWithBiometrics(localizedReason);
    if (!ok) return false;
    await setPin(newPin);
    return true;
  }

  /// Forgot-PIN Flow #2 (PRD H-10): when biometrics is disabled, atomically
  /// wipes all 13 local tables and clears PIN so the user can restore from a
  /// `.pouchy` backup or start fresh.
  Future<void> wipeLocalDataAndResetPin(AppDatabase db) async {
    await db.transaction(() async {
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
    });
    await disablePin();
  }
}
