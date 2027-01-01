import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Persisted PBKDF2-HMAC-SHA256 hash record for a 6-digit app PIN (PRD H-10).
final class PinRecord {
  const PinRecord({
    required this.saltBase64,
    required this.hashBase64,
    required this.iterations,
  });

  final String saltBase64;
  final String hashBase64;
  final int iterations;

  String toJsonString() => jsonEncode({
    'salt': saltBase64,
    'hash': hashBase64,
    'iterations': iterations,
  });

  static PinRecord? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final salt = map['salt'];
      final hash = map['hash'];
      final iterations = map['iterations'];
      if (salt is! String ||
          salt.isEmpty ||
          hash is! String ||
          hash.isEmpty ||
          iterations is! int ||
          iterations <= 0) {
        return null;
      }
      return PinRecord(
        saltBase64: salt,
        hashBase64: hash,
        iterations: iterations,
      );
    } on Object {
      return null;
    }
  }
}

/// Pure-Dart PBKDF2-HMAC-SHA256 PIN hasher (100,000 iterations + 16-byte salt)
/// with constant-time verification (PRD H-10).
final class PinHasher {
  PinHasher({this.iterations = defaultIterations, Random? rng})
    : _rng = rng ?? Random.secure();

  static const int defaultIterations = 100000;
  static const int _saltLength = 16;
  static final RegExp _pinRegex = RegExp(r'^\d{6}$');

  final int iterations;
  final Random _rng;

  static bool isValidPin(String pin) => _pinRegex.hasMatch(pin);

  /// Hashes a 6-digit [pin] with a fresh random 16-byte salt.
  Future<PinRecord> hashPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError.value(pin, 'pin', 'PIN must be exactly 6 digits');
    }
    final salt = _randomBytes(_saltLength);
    final derived = await _derive(pin, salt, iterations);
    return PinRecord(
      saltBase64: base64Encode(salt),
      hashBase64: base64Encode(derived),
      iterations: iterations,
    );
  }

  /// Verifies [pin] against [record] using constant-time byte comparison.
  Future<bool> verifyPin(String pin, PinRecord record) async {
    if (!isValidPin(pin)) return false;
    final salt = base64Decode(record.saltBase64);
    final expected = base64Decode(record.hashBase64);
    final actual = await _derive(pin, salt, record.iterations);
    return _constantTimeEquals(actual, expected);
  }

  Future<List<int>> _derive(String pin, List<int> salt, int count) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: count,
      bits: 256,
    );
    final key = await pbkdf2.deriveKeyFromPassword(password: pin, nonce: salt);
    return key.extractBytes();
  }

  Uint8List _randomBytes(int length) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = _rng.nextInt(256);
    }
    return out;
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
