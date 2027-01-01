import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/onboarding/data/onboarding_repository.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';
import 'package:pouchy_app/features/security/data/security_repository.dart';
import 'package:pouchy_app/features/security/domain/backup_reminder_policy.dart';
import 'package:pouchy_app/features/security/domain/pin_hasher.dart';

final class _InMemoryKeyValueStore implements SecurityKeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

final class _FakeBiometrics implements BiometricAuthenticator {
  bool available = true;
  bool shouldSucceed = true;

  @override
  Future<bool> authenticate(String localizedReason) async => shouldSucceed;

  @override
  Future<bool> isAvailable() async => available;
}

void main() {
  group('PinHasher (PBKDF2-HMAC-SHA256 — PRD H-10)', () {
    final hasher = PinHasher(iterations: 1000);

    test('hashes and verifies 6-digit PINs with unique random salts', () async {
      final r1 = await hasher.hashPin('123456');
      final r2 = await hasher.hashPin('123456');
      expect(r1.saltBase64, isNot(r2.saltBase64));
      expect(r1.hashBase64, isNot(r2.hashBase64));

      expect(await hasher.verifyPin('123456', r1), isTrue);
      expect(await hasher.verifyPin('654321', r1), isFalse);
      expect(await hasher.verifyPin('123', r1), isFalse);

      // JSON round-trip & malformed record handling
      final parsed = PinRecord.tryParse(r1.toJsonString());
      expect(parsed, isNotNull);
      expect(await hasher.verifyPin('123456', parsed!), isTrue);

      expect(PinRecord.tryParse(null), isNull);
      expect(PinRecord.tryParse(''), isNull);
      expect(PinRecord.tryParse('not-json'), isNull);
      expect(PinRecord.tryParse('[]'), isNull);
      expect(
        PinRecord.tryParse('{"salt":"","hash":"x","iterations":1}'),
        isNull,
      );
      expect(
        PinRecord.tryParse('{"salt":"a","hash":"b","iterations":0}'),
        isNull,
      );

      // Mismatched hash length fails safely in constant-time check
      const badLen = PinRecord(
        saltBase64: 'AAAAAAAAAAAAAAAAAAAAAA==',
        hashBase64: 'AAAA',
        iterations: 1000,
      );
      expect(await hasher.verifyPin('123456', badLen), isFalse);
    });

    test('rejects non-6-digit PIN on hashPin', () async {
      await expectLater(() => hasher.hashPin('12345'), throwsArgumentError);
      await expectLater(() => hasher.hashPin('12345a'), throwsArgumentError);
    });
  });

  group('BackupReminderPolicy (7-day / 30-day — PRD H-10)', () {
    final now = DateTime.utc(2026, 5, 10);

    test(
      'handles missing firstLaunchAt and never-backed-up <7 vs >=7 days',
      () {
        final noLaunch = BackupReminderPolicy.evaluate(
          now: now,
          firstLaunchAt: null,
          lastBackupAt: null,
        );
        expect(noLaunch.shouldRemind, isFalse);
        expect(noLaunch.isNeverBackedUp, isTrue);

        final day6 = BackupReminderPolicy.evaluate(
          now: now,
          firstLaunchAt: now.subtract(const Duration(days: 6)),
          lastBackupAt: null,
        );
        expect(day6.shouldRemind, isFalse);
        expect(day6.daysElapsed, 6);

        final day7 = BackupReminderPolicy.evaluate(
          now: now,
          firstLaunchAt: now.subtract(const Duration(days: 7)),
          lastBackupAt: null,
        );
        expect(day7.shouldRemind, isTrue);
        expect(day7.isNeverBackedUp, isTrue);
        expect(day7.daysElapsed, 7);

        // Clock skew (future firstLaunchAt) clamps to 0
        final skewed = BackupReminderPolicy.evaluate(
          now: now,
          firstLaunchAt: now.add(const Duration(days: 2)),
          lastBackupAt: null,
        );
        expect(skewed.daysElapsed, 0);
        expect(skewed.shouldRemind, isFalse);
      },
    );

    test('handles backed-up <30 vs >=30 days and clock skew', () {
      final day29 = BackupReminderPolicy.evaluate(
        now: now,
        firstLaunchAt: now.subtract(const Duration(days: 100)),
        lastBackupAt: now.subtract(const Duration(days: 29)),
      );
      expect(day29.shouldRemind, isFalse);
      expect(day29.isNeverBackedUp, isFalse);
      expect(day29.daysElapsed, 29);

      final day30 = BackupReminderPolicy.evaluate(
        now: now,
        firstLaunchAt: now.subtract(const Duration(days: 100)),
        lastBackupAt: now.subtract(const Duration(days: 30)),
      );
      expect(day30.shouldRemind, isTrue);
      expect(day30.isNeverBackedUp, isFalse);
      expect(day30.daysElapsed, 30);

      final skewed = BackupReminderPolicy.evaluate(
        now: now,
        firstLaunchAt: now.subtract(const Duration(days: 10)),
        lastBackupAt: now.add(const Duration(days: 5)),
      );
      expect(skewed.daysElapsed, 0);
      expect(skewed.shouldRemind, isFalse);
    });
  });

  group('SecurityRepository (PIN, Biometrics, Forgot-PIN — PRD H-10)', () {
    late _InMemoryKeyValueStore store;
    late _FakeBiometrics biometrics;
    late SecurityRepository repo;

    setUp(() {
      store = _InMemoryKeyValueStore();
      biometrics = _FakeBiometrics();
      repo = SecurityRepository(
        store: store,
        biometrics: biometrics,
        hasher: PinHasher(iterations: 1000),
      );
    });

    test(
      'full PIN & Biometrics lifecycle + Forgot-PIN biometric reset',
      () async {
        expect(await repo.isPinEnabled(), isFalse);
        expect(await repo.verifyPin('123456'), isFalse);
        expect(await repo.isBiometricsAvailable(), isTrue);
        expect(await repo.isBiometricsEnabled(), isFalse);
        expect(await repo.authenticateWithBiometrics('Unlock'), isFalse);

        // Cannot enable biometrics before PIN
        await expectLater(
          () => repo.setBiometricsEnabled(true),
          throwsStateError,
        );

        // Enable PIN
        await repo.setPin('123456');
        expect(await repo.isPinEnabled(), isTrue);
        expect(await repo.verifyPin('123456'), isTrue);
        expect(await repo.verifyPin('000000'), isFalse);

        // Enable biometrics
        await repo.setBiometricsEnabled(true);
        expect(await repo.isBiometricsEnabled(), isTrue);
        expect(await repo.authenticateWithBiometrics('Unlock'), isTrue);

        // Biometrics unavailable returns false
        biometrics.available = false;
        expect(await repo.authenticateWithBiometrics('Unlock'), isFalse);
        biometrics.available = true;

        // Forgot-PIN Flow #1: biometric reset with zero data loss
        await expectLater(
          () => repo.resetPinWithBiometrics(
            newPin: 'bad',
            localizedReason: 'Reset',
          ),
          throwsArgumentError,
        );
        biometrics.shouldSucceed = false;
        expect(
          await repo.resetPinWithBiometrics(
            newPin: '654321',
            localizedReason: 'Reset',
          ),
          isFalse,
        );
        biometrics.shouldSucceed = true;
        expect(
          await repo.resetPinWithBiometrics(
            newPin: '654321',
            localizedReason: 'Reset',
          ),
          isTrue,
        );
        expect(await repo.verifyPin('654321'), isTrue);
        expect(await repo.verifyPin('123456'), isFalse);

        // Disable biometrics & PIN
        await repo.setBiometricsEnabled(false);
        expect(await repo.isBiometricsEnabled(), isFalse);
        await repo.disablePin();
        expect(await repo.isPinEnabled(), isFalse);
      },
    );

    test('Forgot-PIN Flow #2 wipes all local tables and resets PIN', () async {
      final db = AppDatabase(NativeDatabase.memory());
      try {
        await OnboardingRepository(db).completeOnboarding(
          template: PersonaTemplate.office,
          cycleBudget: 8000000,
          cycleStartDay: 1,
          today: const LocalDate(2026, 4, 1),
        );
        await repo.setPin('111111');
        expect((await db.select(db.wallets).get()).isNotEmpty, isTrue);

        await repo.wipeLocalDataAndResetPin(db);

        expect(await repo.isPinEnabled(), isFalse);
        expect(await db.select(db.wallets).get(), isEmpty);
        expect(await db.select(db.categories).get(), isEmpty);
        expect(await db.select(db.appSettings).get(), isEmpty);
      } finally {
        await db.close();
      }
    });
  });
}
