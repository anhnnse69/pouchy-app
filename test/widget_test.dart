import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pouchy_app/app.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/database/database_provider.dart';
import 'package:pouchy_app/core/utils/money_format.dart';
import 'package:pouchy_app/features/dashboard/domain/daily_safe_to_spend.dart';
import 'package:pouchy_app/features/security/data/security_repository.dart';

final class _FakeStore implements SecurityKeyValueStore {
  @override
  Future<void> delete(String key) async {}
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String value) async {}
}

final class _FakeBio implements BiometricAuthenticator {
  @override
  Future<bool> authenticate(String localizedReason) async => false;
  @override
  Future<bool> isAvailable() async => false;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'transitions Splash -> 4-tab shell, renders Daily Limit, and toggles Privacy Mode',
    (tester) async {
      const sampleSnapshot = DashboardSnapshot(
        remainingDays: 30,
        result: DailySafeToSpendResult(
          dailyLimit: 100000,
          safeToSpendToday: 70000,
          status: BudgetHealthStatus.normal,
          overspendAmount: 0,
        ),
      );

      const samplePreset = QuickPreset(
        id: 'p1',
        label: 'Cà phê',
        amount: 30000,
        type: 'expense',
        walletId: 'wallet_cash',
        countsTowardBudget: 1,
        iconKey: 'coffee',
        sortOrder: 0,
        createdAt: 1,
        updatedAt: 1,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            securityRepositoryProvider.overrideWithValue(
              SecurityRepository(store: _FakeStore(), biometrics: _FakeBio()),
            ),
            onboardingCompletedProvider.overrideWith((_) async => true),
            dashboardSnapshotProvider.overrideWith((_) async => sampleSnapshot),
            quickPresetsProvider.overrideWith(
              (_) => Stream.value([samplePreset]),
            ),
            recentTransactionsProvider.overrideWith(
              (_) => Stream.value(const []),
            ),
          ],
          child: const PouchyApp(),
        ),
      );

      // Advance past SplashScreen minimum display duration (900ms) -> /home.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Pouchy'), findsOneWidget);
      expect(find.text('Hôm nay còn tiêu được'), findsOneWidget);
      expect(find.text('70.000 đ'), findsOneWidget);
      expect(find.text('Cà phê'), findsOneWidget);
      expect(find.text('30.000 đ'), findsOneWidget);

      // Toggle Privacy Eye masks monetary figures
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(MoneyFormat.maskedVnd), findsOneWidget);
      expect(find.text('70.000 đ'), findsNothing);
    },
  );
}
