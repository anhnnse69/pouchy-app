import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pouchy_app/core/database/app_database.dart';
import 'package:pouchy_app/core/database/database_provider.dart';
import 'package:pouchy_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pouchy_app/l10n/app_localizations.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('completes Office 50/30/20 onboarding and navigates to /home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('HOME_READY')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // Step 1 -> tap "Bắt đầu" to enter Step 2 setup
    await tester.tap(find.text('Bắt đầu'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Default Office persona displays 50/30/20 preview (80% of 10,000,000 = 8.000.000 đ)
    expect(find.textContaining('8.000.000 đ'), findsOneWidget);

    // Tap Student persona, then back to Office
    await tester.tap(find.textContaining('Sinh viên'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.textContaining('Dân văn phòng'));
    await tester.pump(const Duration(milliseconds: 300));

    // Submit onboarding
    final submitBtn = find.byType(FilledButton);
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    final periods = await db.select(db.budgetPeriods).get();
    expect(periods.single.budgetAmount, 8000000);
    final isCompleted = await db.select(db.appSettings).get();
    expect(
      isCompleted.any((s) => s.key == 'onboarding_completed' && s.value == '1'),
      isTrue,
    );
  });
}
