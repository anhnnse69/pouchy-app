import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pouchy_app/core/backup/backup_models.dart';
import 'package:pouchy_app/core/backup/database_snapshot_codec.dart';
import 'package:pouchy_app/core/backup/local_file_backup_service.dart';
import 'package:pouchy_app/core/backup/pouchy_crypto_envelope.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/database/database_connection.dart';

/// Seeds all 13 database tables with realistic Vietnamese + ASCII data so
/// snapshot round-trip tests verify every table and foreign-key relationship.
Future<void> _seedAllTables(AppDatabase db) async {
  const t0 = 1776000000000;
  await db
      .into(db.appSettings)
      .insert(
        AppSettingsCompanion.insert(
          key: 'onboarding_completed',
          value: 'true',
          updatedAt: t0,
        ),
      );
  await db
      .into(db.wallets)
      .insert(
        WalletsCompanion.insert(
          id: 'w_cash',
          name: 'Tiền mặt',
          type: 'cash',
          initialBalance: const Value(1000000),
          iconKey: 'wallet',
          colorHex: '#2C7A68',
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.wallets)
      .insert(
        WalletsCompanion.insert(
          id: 'w_bank',
          name: 'Tài khoản A',
          type: 'bank',
          initialBalance: const Value(5000000),
          iconKey: 'account_balance',
          colorHex: '#124B5B',
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.savingsJars)
      .insert(
        SavingsJarsCompanion.insert(
          id: 'j_laptop',
          name: 'Heo đất Laptop',
          targetAmount: 20000000,
          iconKey: 'savings',
          colorHex: '#F2B84B',
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.categories)
      .insert(
        CategoriesCompanion.insert(
          id: 'c_food',
          name: 'Ăn uống',
          type: 'expense',
          iconKey: 'restaurant',
          colorHex: '#C9684B',
          groupTag: const Value('needs'),
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.budgetPeriods)
      .insert(
        BudgetPeriodsCompanion.insert(
          id: 'bp_2026_04',
          startDate: '2026-04-01',
          endDate: '2026-04-30',
          budgetAmount: 8000000,
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.categoryBudgets)
      .insert(
        CategoryBudgetsCompanion.insert(
          id: 'cb_food',
          budgetPeriodId: 'bp_2026_04',
          categoryId: 'c_food',
          limitAmount: 3000000,
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.balanceCheckpoints)
      .insert(
        BalanceCheckpointsCompanion.insert(
          id: 'chk_1',
          walletId: 'w_cash',
          checkedAt: t0,
          ledgerRealBalance: 1000000,
          reportedBalance: 980000,
          note: const Value('Weekly check-in'),
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.subscriptions)
      .insert(
        SubscriptionsCompanion.insert(
          id: 'sub_netflix',
          name: 'Netflix',
          type: 'service',
          currentAmount: 260000,
          walletId: 'w_bank',
          categoryId: const Value('c_food'),
          billingCycle: 'monthly',
          executionMode: 'remind_confirm',
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.subscriptionPriceHistory)
      .insert(
        SubscriptionPriceHistoryCompanion.insert(
          id: 'sph_1',
          subscriptionId: 'sub_netflix',
          oldAmount: const Value(220000),
          newAmount: 260000,
          effectiveFrom: '2026-04-01',
          note: const Value('Price increase'),
          createdAt: t0,
        ),
      );
  await db
      .into(db.subscriptionOccurrences)
      .insert(
        SubscriptionOccurrencesCompanion.insert(
          id: 'occ_1',
          subscriptionId: 'sub_netflix',
          dueDate: '2026-04-15',
          expectedAmount: 260000,
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.quickPresets)
      .insert(
        QuickPresetsCompanion.insert(
          id: 'qp_pho',
          label: 'Phở sáng',
          amount: 45000,
          type: 'expense',
          walletId: 'w_cash',
          categoryId: const Value('c_food'),
          iconKey: 'restaurant',
          createdAt: t0,
          updatedAt: t0,
        ),
      );
  await db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          id: 'tx_1',
          type: 'expense',
          amount: 45000,
          countsTowardBudget: const Value(1),
          walletId: 'w_cash',
          categoryId: const Value('c_food'),
          note: const Value('Phở bò, "đặc biệt"\nQuận 1'),
          occurredAt: t0 + 1000,
          createdAt: t0 + 1000,
          updatedAt: t0 + 1000,
        ),
      );
  await db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          id: 'tx_2',
          type: 'jar_deposit',
          amount: 200000,
          countsTowardBudget: const Value(0),
          walletId: 'w_bank',
          jarId: const Value('j_laptop'),
          note: const Value('Góp ống heo'),
          occurredAt: t0 + 2000,
          createdAt: t0 + 2000,
          updatedAt: t0 + 2000,
        ),
      );
  await db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          id: 'tx_3',
          type: 'transfer',
          amount: 500000,
          walletId: 'w_bank',
          toWalletId: const Value('w_cash'),
          note: const Value('Rút tiền mặt'),
          occurredAt: t0 + 3000,
          createdAt: t0 + 3000,
          updatedAt: t0 + 3000,
        ),
      );
  await db
      .into(db.transactions)
      .insert(
        TransactionsCompanion.insert(
          id: 'tx_deleted',
          type: 'expense',
          amount: 99000,
          walletId: 'w_cash',
          note: const Value('Soft deleted'),
          occurredAt: t0 + 4000,
          createdAt: t0 + 4000,
          updatedAt: t0 + 4000,
          deletedAt: const Value(t0 + 5000),
        ),
      );
  await db
      .into(db.nlpKeywordRules)
      .insert(
        NlpKeywordRulesCompanion.insert(
          id: 'nlp_pho',
          keyword: 'pho',
          categoryId: 'c_food',
          txType: 'expense',
          updatedAt: t0,
        ),
      );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pouchy_backup_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('LocalFileBackupService & Cross-OS .pouchy E2EE (PRD H-10)', () {
    test(
      'exports .pouchy from encrypted DB #1 and restores cleanly into DB #2 with a different db_key',
      () async {
        // Simulate Device A with db_key_A
        final dbFileA = File(p.join(tempDir.path, 'device_a.db'));
        final dbA = AppDatabase(
          openEncryptedDatabaseFile(
            dbFileA,
            'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
          ),
        );
        // Simulate Device B (or reinstalled app) with completely different db_key_B
        final dbFileB = File(p.join(tempDir.path, 'device_b.db'));
        final dbB = AppDatabase(
          openEncryptedDatabaseFile(
            dbFileB,
            'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
          ),
        );

        try {
          await _seedAllTables(dbA);
          final balancesA = await dbA.getWalletBalances();
          final jarsA = await dbA.getJarBalances();

          // Use default PouchyCryptoEnvelope constructor to cover production defaults
          final serviceA = LocalFileBackupService(
            dbA,
            envelope: PouchyCryptoEnvelope(iterations: 1000),
          );
          final serviceB = LocalFileBackupService(
            dbB,
            envelope: PouchyCryptoEnvelope(iterations: 1000),
          );

          expect(await serviceA.getLastBackupAt(), isNull);

          final backupFile = File(p.join(tempDir.path, 'portable.pouchy'));
          final exportTime = DateTime.utc(2026, 4, 20, 12, 30);
          await serviceA.exportEncryptedPouchy(
            destination: backupFile,
            password: 'strong-passphrase-2026',
            now: exportTime,
          );

          expect(await backupFile.exists(), isTrue);
          expect(await serviceA.getLastBackupAt(), exportTime);

          final summary = await serviceB.importEncryptedPouchy(
            source: backupFile,
            password: 'strong-passphrase-2026',
          );

          expect(summary.walletCount, 2);
          expect(summary.jarCount, 1);
          expect(summary.transactionCount, 3); // excludes soft-deleted tx
          expect(summary.subscriptionCount, 1);
          expect(summary.exportedAt, exportTime);

          // Verify derived balances match 100% on Device B
          final balancesB = await dbB.getWalletBalances();
          final jarsB = await dbB.getJarBalances();
          expect(balancesB.length, balancesA.length);
          for (var i = 0; i < balancesA.length; i++) {
            expect(balancesB[i].walletId, balancesA[i].walletId);
            expect(balancesB[i].realBalance, balancesA[i].realBalance);
            expect(balancesB[i].reservedInJars, balancesA[i].reservedInJars);
            expect(
              balancesB[i].availableBalance,
              balancesA[i].availableBalance,
            );
          }
          expect(jarsB.single.currentAmount, jarsA.single.currentAmount);

          // Verify all auxiliary tables survived
          expect((await dbB.select(dbB.categoryBudgets).get()).length, 1);
          expect((await dbB.select(dbB.balanceCheckpoints).get()).length, 1);
          expect(
            (await dbB.select(dbB.subscriptionPriceHistory).get()).length,
            1,
          );
          expect(
            (await dbB.select(dbB.subscriptionOccurrences).get()).length,
            1,
          );
          expect((await dbB.select(dbB.quickPresets).get()).length, 1);
          expect((await dbB.select(dbB.nlpKeywordRules).get()).length, 1);
        } finally {
          await dbA.close();
          await dbB.close();
        }
      },
    );

    test(
      'wrong password fails cleanly without altering existing DB data',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        try {
          await _seedAllTables(db);
          final service = LocalFileBackupService(
            db,
            envelope: PouchyCryptoEnvelope(iterations: 1000),
          );
          final backupFile = File(p.join(tempDir.path, 'locked.pouchy'));
          await service.exportEncryptedPouchy(
            destination: backupFile,
            password: 'correct-password',
          );

          await expectLater(
            () => service.importEncryptedPouchy(
              source: backupFile,
              password: 'wrong-password',
            ),
            throwsA(
              isA<BackupException>().having(
                (e) => e.code,
                'code',
                BackupErrorCode.wrongPasswordOrCorrupted,
              ),
            ),
          );

          // Live DB must remain 100% intact
          expect((await db.select(db.wallets).get()).length, 2);
          expect((await db.select(db.transactions).get()).length, 4);
        } finally {
          await db.close();
        }
      },
    );

    test('supports plain JSON export and atomic import round-trip', () async {
      final db1 = AppDatabase(NativeDatabase.memory());
      final db2 = AppDatabase(NativeDatabase.memory());
      try {
        await _seedAllTables(db1);
        final service1 = LocalFileBackupService(db1);
        final service2 = LocalFileBackupService(db2);
        final jsonFile = File(p.join(tempDir.path, 'plain.json'));

        await service1.exportPlainJson(destination: jsonFile);
        expect(await service1.getLastBackupAt(), isNotNull);

        final summary = await service2.importPlainJson(source: jsonFile);
        expect(summary.walletCount, 2);
        expect(summary.transactionCount, 3);
      } finally {
        await db1.close();
        await db2.close();
      }
    });

    test('exports UTF-8 BOM CSV with proper RFC 4180 escaping', () async {
      final db = AppDatabase(NativeDatabase.memory());
      try {
        await _seedAllTables(db);
        final service = LocalFileBackupService(db);
        final csvFile = File(p.join(tempDir.path, 'transactions.csv'));

        await service.exportCsv(destination: csvFile);
        final rawBytes = await csvFile.readAsBytes();
        expect(rawBytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
        final content = utf8.decode(rawBytes);

        expect(
          content,
          contains(
            'occurred_at,type,amount,currency,wallet,to_wallet,category,jar,'
            'counts_toward_budget,note',
          ),
        );
        // Escaped quotes, comma, and newline in note
        expect(content, contains('"Phở bò, ""đặc biệt""\nQuận 1"'));
        // Transfer row resolves destination wallet name
        expect(content, contains('Tài khoản A,Tiền mặt'));
        // Jar deposit row resolves jar name
        expect(content, contains('Heo đất Laptop'));
        // Soft-deleted row excluded
        expect(content, isNot(contains('Soft deleted')));
      } finally {
        await db.close();
      }
    });

    test('throws fileNotFound for missing backup files and handles bad '
        'last_backup_at', () async {
      final db = AppDatabase(NativeDatabase.memory());
      try {
        final service = LocalFileBackupService(db);
        final missing = File(p.join(tempDir.path, 'does_not_exist.pouchy'));

        await expectLater(
          () => service.importEncryptedPouchy(source: missing, password: 'pw'),
          throwsA(
            isA<BackupException>().having(
              (e) => e.code,
              'code',
              BackupErrorCode.fileNotFound,
            ),
          ),
        );
        await expectLater(
          () => service.importPlainJson(source: missing),
          throwsA(
            isA<BackupException>().having(
              (e) => e.code,
              'code',
              BackupErrorCode.fileNotFound,
            ),
          ),
        );

        // Non-integer last_backup_at returns null safely
        await db
            .into(db.appSettings)
            .insert(
              AppSettingsCompanion.insert(
                key: LocalFileBackupService.lastBackupAtKey,
                value: 'not-a-timestamp',
                updatedAt: 1,
              ),
            );
        expect(await service.getLastBackupAt(), isNull);
      } finally {
        await db.close();
      }
    });
  });

  group('PouchyCryptoEnvelope edge cases & validation', () {
    final envelope = PouchyCryptoEnvelope(iterations: 1000);

    test('rejects empty password on seal and open', () async {
      await expectLater(
        () => envelope.seal(jsonPayload: '{}', password: ''),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupErrorCode.emptyPassword,
          ),
        ),
      );
      await expectLater(
        () => envelope.open(envelopeBytes: Uint8List(0), password: ''),
        throwsA(
          isA<BackupException>().having(
            (e) => e.code,
            'code',
            BackupErrorCode.emptyPassword,
          ),
        ),
      );
    });

    test('rejects malformed envelopes, bad versions, bad base64, bad gzip, '
        'and checksum mismatch', () async {
      Future<void> expectOpenError(
        Object jsonOrRaw,
        BackupErrorCode expected,
      ) async {
        final bytes = jsonOrRaw is String
            ? Uint8List.fromList(utf8.encode(jsonOrRaw))
            : Uint8List.fromList(utf8.encode(jsonEncode(jsonOrRaw)));
        await expectLater(
          () => envelope.open(envelopeBytes: bytes, password: 'pw'),
          throwsA(
            isA<BackupException>().having((e) => e.code, 'code', expected),
          ),
        );
      }

      // 1. Not JSON / not Map
      await expectOpenError('not-json', BackupErrorCode.invalidFormat);
      await expectOpenError('[]', BackupErrorCode.invalidFormat);

      // 2. Wrong magic
      await expectOpenError({'magic': 'OTHER'}, BackupErrorCode.invalidFormat);

      // 3. Unsupported format_version
      await expectOpenError({
        'magic': PouchyCryptoEnvelope.magic,
        'format_version': 99,
      }, BackupErrorCode.unsupportedVersion);

      // 4. Invalid iterations
      await expectOpenError({
        'magic': PouchyCryptoEnvelope.magic,
        'format_version': 1,
        'iterations': 0,
      }, BackupErrorCode.invalidFormat);

      // 5. Missing base64 field
      await expectOpenError({
        'magic': PouchyCryptoEnvelope.magic,
        'format_version': 1,
        'iterations': 1000,
      }, BackupErrorCode.invalidFormat);

      // 6. Malformed base64 field
      await expectOpenError({
        'magic': PouchyCryptoEnvelope.magic,
        'format_version': 1,
        'iterations': 1000,
        'salt': '%%%not-base64%%%',
      }, BackupErrorCode.invalidFormat);

      // 7. Missing sha256
      final validBytes = await envelope.seal(
        jsonPayload: '{"ok":true}',
        password: 'pw',
      );
      final validMap =
          jsonDecode(utf8.decode(validBytes)) as Map<String, dynamic>;

      final noSha = Map<String, dynamic>.from(validMap)..remove('sha256');
      await expectOpenError(noSha, BackupErrorCode.invalidFormat);

      // 8. Checksum mismatch
      final badSha = Map<String, dynamic>.from(validMap)
        ..['sha256'] = '00000000';
      await expectOpenError(badSha, BackupErrorCode.checksumMismatch);

      // 9. Valid AES-GCM ciphertext containing non-gzip bytes
      final salt = List<int>.filled(16, 1);
      final nonce = List<int>.filled(12, 2);
      final key = await Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: 1000,
        bits: 256,
      ).deriveKeyFromPassword(password: 'pw', nonce: salt);
      final box = await AesGcm.with256bits().encrypt(
        utf8.encode('not-gzip-data'),
        secretKey: key,
        nonce: nonce,
      );
      await expectOpenError({
        'magic': PouchyCryptoEnvelope.magic,
        'format_version': 1,
        'iterations': 1000,
        'salt': base64Encode(salt),
        'nonce': base64Encode(box.nonce),
        'mac': base64Encode(box.mac.bytes),
        'sha256': 'abcd',
        'ciphertext': base64Encode(box.cipherText),
      }, BackupErrorCode.wrongPasswordOrCorrupted);

      // Verify BackupException.toString
      const ex = BackupException(BackupErrorCode.invalidFormat, 'bad');
      expect(ex.toString(), 'BackupException(invalidFormat): bad');
    });
  });

  group('DatabaseSnapshotCodec validation edge cases', () {
    const codec = DatabaseSnapshotCodec();

    test('rejects invalid JSON, wrong format, future version, missing fields, '
        'and malformed rows', () async {
      final db = AppDatabase(NativeDatabase.memory());
      try {
        Future<void> expectImportError(
          String input,
          BackupErrorCode expected,
        ) async {
          await expectLater(
            () => codec.importSnapshotJson(db, input),
            throwsA(
              isA<BackupException>().having((e) => e.code, 'code', expected),
            ),
          );
        }

        await expectImportError('not-json', BackupErrorCode.invalidFormat);
        await expectImportError(
          jsonEncode({'format': 'other'}),
          BackupErrorCode.invalidFormat,
        );
        await expectImportError(
          jsonEncode({
            'format': DatabaseSnapshotCodec.formatId,
            'format_version': 99,
            'schema_version': 1,
          }),
          BackupErrorCode.unsupportedVersion,
        );
        await expectImportError(
          jsonEncode({
            'format': DatabaseSnapshotCodec.formatId,
            'format_version': 1,
            'schema_version': 99,
          }),
          BackupErrorCode.unsupportedVersion,
        );
        await expectImportError(
          jsonEncode({
            'format': DatabaseSnapshotCodec.formatId,
            'format_version': 1,
            'schema_version': 1,
            'exported_at': 'not-a-date',
          }),
          BackupErrorCode.invalidFormat,
        );
        await expectImportError(
          jsonEncode({
            'format': DatabaseSnapshotCodec.formatId,
            'format_version': 1,
            'schema_version': 1,
            'exported_at': '2026-04-20T00:00:00.000Z',
          }),
          BackupErrorCode.invalidFormat,
        );
        await expectImportError(
          jsonEncode({
            'format': DatabaseSnapshotCodec.formatId,
            'format_version': 1,
            'schema_version': 1,
            'exported_at': '2026-04-20T00:00:00.000Z',
            'tables': {
              'wallets': [
                {'bad': 'row'},
              ],
            },
          }),
          BackupErrorCode.invalidFormat,
        );

        // Empty tables map is valid (restores empty DB cleanly)
        final emptySummary = await codec.importSnapshotJson(
          db,
          jsonEncode({
            'format': DatabaseSnapshotCodec.formatId,
            'format_version': 1,
            'schema_version': 1,
            'exported_at': '2026-04-20T00:00:00.000Z',
            'tables': <String, Object>{},
          }),
        );
        expect(emptySummary.walletCount, 0);
      } finally {
        await db.close();
      }
    });
  });
}
