/// Evaluation result of Pouchy's 7-day / 30-day periodic backup reminder
/// policy (PRD H-10).
final class BackupReminderStatus {
  const BackupReminderStatus({
    required this.shouldRemind,
    required this.isNeverBackedUp,
    required this.daysElapsed,
  });

  final bool shouldRemind;
  final bool isNeverBackedUp;
  final int daysElapsed;
}

/// Pure-Dart policy enforcing PRD H-10 free-user data-loss protection:
/// - First reminder after **7 days** if the user has never backed up.
/// - Recurring reminder every **30 days** after the most recent backup.
abstract final class BackupReminderPolicy {
  static const int firstReminderDays = 7;
  static const int recurringReminderDays = 30;

  static BackupReminderStatus evaluate({
    required DateTime now,
    required DateTime? firstLaunchAt,
    required DateTime? lastBackupAt,
  }) {
    final nowUtc = now.toUtc();
    if (lastBackupAt == null) {
      if (firstLaunchAt == null) {
        return const BackupReminderStatus(
          shouldRemind: false,
          isNeverBackedUp: true,
          daysElapsed: 0,
        );
      }
      final days = nowUtc.difference(firstLaunchAt.toUtc()).inDays;
      final clamped = days < 0 ? 0 : days;
      return BackupReminderStatus(
        shouldRemind: clamped >= firstReminderDays,
        isNeverBackedUp: true,
        daysElapsed: clamped,
      );
    }

    final days = nowUtc.difference(lastBackupAt.toUtc()).inDays;
    final clamped = days < 0 ? 0 : days;
    return BackupReminderStatus(
      shouldRemind: clamped >= recurringReminderDays,
      isNeverBackedUp: false,
      daysElapsed: clamped,
    );
  }
}
