import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/database/database_connection.dart';
import 'package:pouchy_app/core/database/db_key_store.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('AppDatabase — Encryption PoC (PRD H-08)', () {
    test('rejects invalid hex keys', () {
      expect(
        () => openEncryptedDatabaseFile(File('ignored.db'), 'short'),
        throwsArgumentError,
      );
    });

    test(
      'encrypts file with SQLite3MultipleCiphers and rejects wrong/missing key',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'pouchy_enc_test_',
        );
        addTearDown(() => tempDir.delete(recursive: true));

        final dbFile = File(p.join(tempDir.path, 'encrypted.db'));
        final keyA = generateHexKey256();
        final keyB = generateHexKey256();

        // 1. Create encrypted DB with keyA and write a row.
        final db1 = AppDatabase(openEncryptedDatabaseFile(dbFile, keyA));
        await db1
            .into(db1.appSettings)
            .insert(
              AppSettingsCompanion.insert(
                key: 'cycle_start_day',
                value: '25',
                updatedAt: 1000,
              ),
            );
        await db1.close();

        // 2. Opening with plain SQLite (no key) must fail to read schema/data.
        final rawPlain = sqlite.sqlite3.open(dbFile.path);
        expect(
          () => rawPlain.select('SELECT * FROM app_settings'),
          throwsA(isA<sqlite.SqliteException>()),
        );
        rawPlain.close();

        // 3. Opening with wrong keyB must fail.
        final dbWrong = AppDatabase(openEncryptedDatabaseFile(dbFile, keyB));
        await expectLater(
          () => dbWrong.select(dbWrong.appSettings).get(),
          throwsA(anything),
        );
        await dbWrong.close();

        // 4. Reopening with correct keyA reads the persisted value.
        final db2 = AppDatabase(openEncryptedDatabaseFile(dbFile, keyA));
        final rows = await db2.select(db2.appSettings).get();
        expect(rows.single.value, '25');
        await db2.close();
      },
    );
  });

  group(
    'AppDatabase — Ledger-Derived Balances & Partial Indexes (H-03, H-06, H-07)',
    () {
      late AppDatabase db;

      setUp(() {
        db = AppDatabase(NativeDatabase.memory());
      });

      tearDown(() => db.close());

      test(
        'derives real, reserved, available wallet balances and jar balance',
        () async {
          // Seed Wallet A (1,000,000 initial), Wallet B (0 initial), and 1 Jar.
          await db
              .into(db.wallets)
              .insert(
                WalletsCompanion.insert(
                  id: 'w1',
                  name: 'Bank A',
                  type: 'bank',
                  initialBalance: const Value(1000000),
                  iconKey: 'bank',
                  colorHex: '#124B5B',
                  createdAt: 1,
                  updatedAt: 1,
                ),
              );
          await db
              .into(db.wallets)
              .insert(
                WalletsCompanion.insert(
                  id: 'w2',
                  name: 'Cash',
                  type: 'cash',
                  iconKey: 'cash',
                  colorHex: '#7EE5B5',
                  sortOrder: const Value(1),
                  createdAt: 2,
                  updatedAt: 2,
                ),
              );
          await db
              .into(db.savingsJars)
              .insert(
                SavingsJarsCompanion.insert(
                  id: 'j1',
                  name: 'Laptop',
                  targetAmount: 15000000,
                  iconKey: 'laptop',
                  colorHex: '#F7C948',
                  createdAt: 1,
                  updatedAt: 1,
                ),
              );

          // Earmark 200k into Jar (real stays 1,000,000; available = 800,000).
          await db
              .into(db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  id: 'tx1',
                  type: 'jar_deposit',
                  amount: 200000,
                  walletId: 'w1',
                  jarId: const Value('j1'),
                  occurredAt: 10,
                  createdAt: 10,
                  updatedAt: 10,
                ),
              );
          // Transfer 100k from w1 -> w2.
          await db
              .into(db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  id: 'tx2',
                  type: 'transfer',
                  amount: 100000,
                  walletId: 'w1',
                  toWalletId: const Value('w2'),
                  occurredAt: 11,
                  createdAt: 11,
                  updatedAt: 11,
                ),
              );
          // Soft-deleted expense must be ignored.
          await db
              .into(db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  id: 'tx3',
                  type: 'expense',
                  amount: 500000,
                  walletId: 'w1',
                  occurredAt: 12,
                  createdAt: 12,
                  updatedAt: 12,
                  deletedAt: const Value(13),
                ),
              );

          final walletBalances = await db.getWalletBalances();
          expect(walletBalances, hasLength(2));

          // w1: 1,000,000 - 100,000 transfer = 900,000 real; 200,000 reserved; 700,000 available.
          expect(walletBalances[0].walletId, 'w1');
          expect(walletBalances[0].realBalance, 900000);
          expect(walletBalances[0].reservedInJars, 200000);
          expect(walletBalances[0].availableBalance, 700000);

          // w2: 0 + 100,000 transfer = 100,000 real.
          expect(walletBalances[1].walletId, 'w2');
          expect(walletBalances[1].realBalance, 100000);
          expect(walletBalances[1].reservedInJars, 0);
          expect(walletBalances[1].availableBalance, 100000);

          final jarBalances = await db.getJarBalances();
          expect(jarBalances.single.jarId, 'j1');
          expect(jarBalances.single.currentAmount, 200000);
        },
      );

      test(
        'partial unique index allows recreating soft-deleted budget period (H-07)',
        () async {
          await db
              .into(db.budgetPeriods)
              .insert(
                BudgetPeriodsCompanion.insert(
                  id: 'bp1',
                  startDate: '2026-12-25',
                  endDate: '2027-01-24',
                  budgetAmount: 3000000,
                  createdAt: 1,
                  updatedAt: 1,
                  deletedAt: const Value(2),
                ),
              );

          // Re-inserting same startDate succeeds because bp1 is soft-deleted.
          await db
              .into(db.budgetPeriods)
              .insert(
                BudgetPeriodsCompanion.insert(
                  id: 'bp2',
                  startDate: '2026-12-25',
                  endDate: '2027-01-24',
                  budgetAmount: 5000000,
                  createdAt: 3,
                  updatedAt: 3,
                ),
              );

          // Active duplicate must fail.
          await expectLater(
            () => db
                .into(db.budgetPeriods)
                .insert(
                  BudgetPeriodsCompanion.insert(
                    id: 'bp3',
                    startDate: '2026-12-25',
                    endDate: '2027-01-24',
                    budgetAmount: 6000000,
                    createdAt: 4,
                    updatedAt: 4,
                  ),
                ),
            throwsA(anything),
          );
        },
      );
    },
  );
}
