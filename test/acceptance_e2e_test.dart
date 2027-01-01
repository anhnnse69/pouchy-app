import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pouchy_app/core/backup/local_file_backup_service.dart';
import 'package:pouchy_app/core/backup/pouchy_crypto_envelope.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/database/database_connection.dart';
import 'package:pouchy_app/core/database/database_provider.dart';
import 'package:pouchy_app/core/database/db_key_store.dart';
import 'package:pouchy_app/core/theme/app_theme.dart';
import 'package:pouchy_app/core/utils/local_date.dart';
import 'package:pouchy_app/features/dashboard/presentation/home_screen.dart';
import 'package:pouchy_app/features/onboarding/data/onboarding_repository.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';
import 'package:pouchy_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pouchy_app/features/reports/presentation/reports_screen.dart';
import 'package:pouchy_app/features/settings/presentation/settings_screen.dart';
import 'package:pouchy_app/features/transactions/data/transaction_repository.dart';
import 'package:pouchy_app/features/transactions/presentation/quick_add_sheet.dart';
import 'package:pouchy_app/features/transactions/presentation/transactions_history_screen.dart';
import 'package:pouchy_app/features/wallets/presentation/wallets_screen.dart';
import 'package:pouchy_app/l10n/app_localizations.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Final Acceptance — UI Edge Cases (375px, 1.3x font, Light & Dark)', () {
    Future<void> pumpScreen(
      WidgetTester tester, {
      required AppDatabase db,
      required Widget child,
      required ThemeMode themeMode,
    }) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(body: child),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            pinEnabledProvider.overrideWith((_) async => false),
            biometricsEnabledProvider.overrideWith((_) async => false),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, widget) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: widget!,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump(const Duration(milliseconds: 450));
      final err = tester.takeException();
      expect(
        err,
        isNull,
        reason: 'Failed on ${child.runtimeType} ($themeMode): $err',
      );
    }

    testWidgets(
      'renders all core screens cleanly at 375px + 1.3x Vietnamese text in Light & Dark',
      (tester) async {
        tester.view.physicalSize = const Size(375, 667);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final today = LocalDate.fromDateTime(DateTime.now());
        await OnboardingRepository(db).completeOnboarding(
          template: PersonaTemplate.office,
          cycleBudget: 8000000,
          cycleStartDay: 1,
          today: today,
        );

        final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
        await TransactionRepository(db).addTransaction(
          id: 'tx_long_vi',
          type: 'expense',
          amount: 125000,
          walletId: StarterTemplates.cashWalletId,
          categoryId: StarterTemplates.foodCategoryId,
          note:
              'Ăn trưa bún đậu mắm tôm cùng đồng nghiệp phòng thiết kế sản phẩm',
          occurredAtMs: nowMs,
          nowEpochMs: nowMs,
        );

        final screens = <String, Widget>{
          'Onboarding': const OnboardingScreen(),
          'Home': const HomeScreen(),
          'Wallets': const WalletsScreen(),
          'Reports': const ReportsScreen(),
          'Settings': const SettingsScreen(),
          'History': const TransactionHistoryScreen(),
          'QuickAdd': const QuickAddSheet(),
        };

        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          for (final entry in screens.entries) {
            await pumpScreen(
              tester,
              db: db,
              child: entry.value,
              themeMode: mode,
            );
          }
        }

        // Unmount ProviderScope and flush Drift's 0ms stream cleanup timers.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });

  group('Final Acceptance — Persistence & Encrypted Backup/Restore E2E', () {
    test(
      'fresh DB -> Onboarding -> Add tx -> Reopen -> Export -> Modify -> Restore',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('pouchy_e2e_');
        addTearDown(() => tempDir.delete(recursive: true));

        final dbFile = File('${tempDir.path}/pouchy.db');
        final backupFile = File('${tempDir.path}/backup.pouchy');
        final key = generateHexKey256();

        // 1. Fresh DB -> Onboarding -> Add first transaction
        final db1 = AppDatabase(openEncryptedDatabaseFile(dbFile, key));
        final onboarding1 = OnboardingRepository(db1);
        expect(await onboarding1.isCompleted(), isFalse);

        await onboarding1.completeOnboarding(
          template: PersonaTemplate.office,
          cycleBudget: 8000000,
          cycleStartDay: 1,
          today: const LocalDate(2026, 6, 10),
        );

        final txRepo1 = TransactionRepository(db1);
        final occurredMs = DateTime(
          2026,
          6,
          10,
          12,
        ).toUtc().millisecondsSinceEpoch;
        await txRepo1.addTransaction(
          id: 'tx_first',
          type: 'expense',
          amount: 45000,
          walletId: StarterTemplates.cashWalletId,
          categoryId: StarterTemplates.foodCategoryId,
          note: 'Cơm tấm sườn bì chả',
          occurredAtMs: occurredMs,
        );
        await db1.close();

        // 2. Simulate app restart: reopen encrypted DB and verify persistence
        final db2 = AppDatabase(openEncryptedDatabaseFile(dbFile, key));
        expect(await OnboardingRepository(db2).isCompleted(), isTrue);
        final persistedTxs = await TransactionRepository(db2).watchAll().first;
        expect(persistedTxs, hasLength(1));
        expect(persistedTxs.single.amount, 45000);
        // 3. Export password-encrypted portable .pouchy backup
        final backupService2 = LocalFileBackupService(
          db2,
          envelope: PouchyCryptoEnvelope(iterations: 1000),
        );
        await backupService2.exportEncryptedPouchy(
          destination: backupFile,
          password: 'e2e-backup-password',
        );
        expect(await backupFile.exists(), isTrue);
        await db2.close();

        // 4. Mutate DB (soft-delete the transaction)
        final db3 = AppDatabase(openEncryptedDatabaseFile(dbFile, key));
        await TransactionRepository(db3).softDelete('tx_first');
        expect(await TransactionRepository(db3).watchAll().first, isEmpty);

        // 5. Restore from .pouchy into live DB -> original tx is back!
        final backupService3 = LocalFileBackupService(
          db3,
          envelope: PouchyCryptoEnvelope(iterations: 1000),
        );
        await backupService3.importEncryptedPouchy(
          source: backupFile,
          password: 'e2e-backup-password',
        );
        final restoredTxs = await TransactionRepository(db3).watchAll().first;
        expect(restoredTxs, hasLength(1));
        expect(restoredTxs.single.note, 'Cơm tấm sườn bì chả');
        await db3.close();
      },
    );
  });
}
