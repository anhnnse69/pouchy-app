import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'backup_models.dart';

/// Cross-OS portable E2EE envelope (`.pouchy`) using Gzip + PBKDF2-HMAC-SHA256
/// + AES-256-GCM + SHA-256 integrity verification (PRD H-10).
///
/// Completely independent of the device-bound Keystore/Keychain `db_key`, so
/// backups restore cleanly after reinstall or across Android/iOS/Desktop.
final class PouchyCryptoEnvelope {
  PouchyCryptoEnvelope({this.iterations = defaultPbkdf2Iterations, Random? rng})
    : _rng = rng ?? Random.secure();

  static const String magic = 'POUCHY_E2EE_V1';
  static const int currentFormatVersion = 1;
  static const int defaultPbkdf2Iterations = 100000;
  static const int _saltLength = 16;
  static const int _nonceLength = 12;

  final int iterations;
  final Random _rng;
  final AesGcm _cipher = AesGcm.with256bits();
  final Sha256 _sha256 = Sha256();

  /// Compresses and encrypts [jsonPayload] with [password] into `.pouchy` bytes.
  Future<Uint8List> seal({
    required String jsonPayload,
    required String password,
  }) async {
    if (password.isEmpty) {
      throw const BackupException(
        BackupErrorCode.emptyPassword,
        'Backup password must not be empty.',
      );
    }

    final plainBytes = utf8.encode(jsonPayload);
    final digest = await _sha256.hash(plainBytes);
    final checksumHex = _bytesToHex(digest.bytes);

    final compressed = gzip.encode(plainBytes);
    final salt = _randomBytes(_saltLength);
    final nonce = _randomBytes(_nonceLength);
    final secretKey = await _deriveKey(password, salt, iterations);

    final box = await _cipher.encrypt(
      compressed,
      secretKey: secretKey,
      nonce: nonce,
    );

    final envelope = <String, Object>{
      'magic': magic,
      'format_version': currentFormatVersion,
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': iterations,
      'cipher': 'AES-256-GCM',
      'compression': 'gzip',
      'salt': base64Encode(salt),
      'nonce': base64Encode(box.nonce),
      'mac': base64Encode(box.mac.bytes),
      'sha256': checksumHex,
      'ciphertext': base64Encode(box.cipherText),
    };

    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  /// Decrypts, decompresses, and verifies integrity of [envelopeBytes].
  Future<String> open({
    required Uint8List envelopeBytes,
    required String password,
  }) async {
    if (password.isEmpty) {
      throw const BackupException(
        BackupErrorCode.emptyPassword,
        'Backup password must not be empty.',
      );
    }

    final Map<String, dynamic> map = _parseEnvelopeJson(envelopeBytes);

    if (map['magic'] != magic) {
      throw const BackupException(
        BackupErrorCode.invalidFormat,
        'File is not a valid Pouchy encrypted backup.',
      );
    }

    final formatVersion = map['format_version'];
    if (formatVersion is! int || formatVersion > currentFormatVersion) {
      throw BackupException(
        BackupErrorCode.unsupportedVersion,
        'Unsupported .pouchy format version: $formatVersion',
      );
    }

    final kdfIterations = map['iterations'];
    if (kdfIterations is! int || kdfIterations <= 0) {
      throw const BackupException(
        BackupErrorCode.invalidFormat,
        'Invalid KDF iteration count.',
      );
    }

    final salt = _decodeBase64Field(map, 'salt');
    final nonce = _decodeBase64Field(map, 'nonce');
    final macBytes = _decodeBase64Field(map, 'mac');
    final cipherText = _decodeBase64Field(map, 'ciphertext');
    final expectedSha = map['sha256'];
    if (expectedSha is! String || expectedSha.isEmpty) {
      throw const BackupException(
        BackupErrorCode.invalidFormat,
        'Missing SHA-256 checksum.',
      );
    }

    final secretKey = await _deriveKey(password, salt, kdfIterations);
    final List<int> compressed;
    try {
      compressed = await _cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: secretKey,
      );
    } on SecretBoxAuthenticationError {
      throw const BackupException(
        BackupErrorCode.wrongPasswordOrCorrupted,
        'Incorrect backup password or corrupted file.',
      );
    }

    final List<int> plainBytes;
    try {
      plainBytes = gzip.decode(compressed);
    } on Object {
      throw const BackupException(
        BackupErrorCode.wrongPasswordOrCorrupted,
        'Failed to decompress backup payload.',
      );
    }

    final actualDigest = await _sha256.hash(plainBytes);
    if (_bytesToHex(actualDigest.bytes) != expectedSha) {
      throw const BackupException(
        BackupErrorCode.checksumMismatch,
        'Backup integrity checksum mismatch.',
      );
    }

    return utf8.decode(plainBytes);
  }

  Future<SecretKey> _deriveKey(
    String password,
    List<int> salt,
    int kdfIterations,
  ) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: kdfIterations,
      bits: 256,
    );
    return pbkdf2.deriveKeyFromPassword(password: password, nonce: salt);
  }

  Map<String, dynamic> _parseEnvelopeJson(Uint8List bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map<String, dynamic>) return decoded;
    } on Object {
      // Handled by uniform BackupException below.
    }
    throw const BackupException(
      BackupErrorCode.invalidFormat,
      'Backup file is not valid JSON envelope data.',
    );
  }

  List<int> _decodeBase64Field(Map<String, dynamic> map, String key) {
    final raw = map[key];
    if (raw is! String || raw.isEmpty) {
      throw BackupException(
        BackupErrorCode.invalidFormat,
        'Missing required envelope field: $key',
      );
    }
    try {
      return base64Decode(raw);
    } on Object {
      throw BackupException(
        BackupErrorCode.invalidFormat,
        'Malformed base64 field: $key',
      );
    }
  }

  Uint8List _randomBytes(int length) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = _rng.nextInt(256);
    }
    return out;
  }

  String _bytesToHex(List<int> bytes) {
    final buf = StringBuffer();
    for (final b in bytes) {
      buf.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }
}
