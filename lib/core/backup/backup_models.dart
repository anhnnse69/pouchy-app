/// Typed error categories for `.pouchy` / JSON backup and restore operations.
enum BackupErrorCode {
  emptyPassword,
  fileNotFound,
  invalidFormat,
  unsupportedVersion,
  wrongPasswordOrCorrupted,
  checksumMismatch,
}

/// Exception thrown when exporting or restoring a Pouchy backup fails.
final class BackupException implements Exception {
  const BackupException(this.code, this.message);

  final BackupErrorCode code;
  final String message;

  @override
  String toString() => 'BackupException(${code.name}): $message';
}

/// Summary of records restored from a `.pouchy` or plain JSON snapshot.
final class BackupSummary {
  const BackupSummary({
    required this.walletCount,
    required this.jarCount,
    required this.transactionCount,
    required this.subscriptionCount,
    required this.exportedAt,
  });

  final int walletCount;
  final int jarCount;
  final int transactionCount;
  final int subscriptionCount;
  final DateTime exportedAt;
}
