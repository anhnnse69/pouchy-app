// coverage:ignore-file
// Thin Riverpod provider wiring; overridden with NativeDatabase.memory() in tests.

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/budgets/domain/budget_period_calculator.dart';
import '../../features/dashboard/domain/daily_safe_to_spend.dart';
import '../../features/onboarding/data/onboarding_repository.dart';
import '../../features/security/data/security_repository.dart';
import '../../features/security/domain/backup_reminder_policy.dart';
import '../../features/subscriptions/data/subscription_repository.dart';
import '../../features/transactions/data/transaction_repository.dart';
import '../../features/wallets/data/wallet_checkin_repository.dart';
import '../backup/local_file_backup_service.dart';
import '../utils/local_date.dart';
import 'app_database.dart';
import 'database_connection.dart';
import 'db_key_store.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(openProductionDatabase(SecureDbKeyStore()));
  ref.onDispose(db.close);
  return db;
});

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(appDatabaseProvider)),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(appDatabaseProvider)),
);

final walletCheckinRepositoryProvider = Provider<WalletCheckinRepository>(
  (ref) => WalletCheckinRepository(ref.watch(appDatabaseProvider)),
);

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => SubscriptionRepository(ref.watch(appDatabaseProvider)),
);

final activeSubscriptionsProvider = StreamProvider<List<Subscription>>(
  (ref) => ref.watch(subscriptionRepositoryProvider).watchActiveSubscriptions(),
);

final pendingSubscriptionOccurrencesProvider =
    StreamProvider<List<SubscriptionOccurrence>>((ref) {
      final today = LocalDate.fromDateTime(DateTime.now());
      return ref
          .watch(subscriptionRepositoryProvider)
          .watchPendingOccurrences(today);
    });

final localFileBackupServiceProvider = Provider<LocalFileBackupService>(
  (ref) => LocalFileBackupService(ref.watch(appDatabaseProvider)),
);

final lastBackupAtProvider = FutureProvider<DateTime?>(
  (ref) => ref.watch(localFileBackupServiceProvider).getLastBackupAt(),
);

final securityRepositoryProvider = Provider<SecurityRepository>(
  (ref) => SecurityRepository(
    store: SecureStorageKeyValueStore(),
    biometrics: LocalAuthBiometricAuthenticator(),
  ),
);

final pinEnabledProvider = FutureProvider<bool>(
  (ref) => ref.watch(securityRepositoryProvider).isPinEnabled(),
);

final biometricsEnabledProvider = FutureProvider<bool>(
  (ref) => ref.watch(securityRepositoryProvider).isBiometricsEnabled(),
);

final backupReminderStatusProvider = FutureProvider<BackupReminderStatus>((
  ref,
) async {
  const firstLaunchKey = 'first_launch_at';
  final db = ref.watch(appDatabaseProvider);
  final now = DateTime.now().toUtc();

  final existing = await (db.select(
    db.appSettings,
  )..where((t) => t.key.equals(firstLaunchKey))).getSingleOrNull();

  DateTime firstLaunchAt;
  if (existing == null || int.tryParse(existing.value) == null) {
    firstLaunchAt = now;
    final ms = now.millisecondsSinceEpoch;
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: firstLaunchKey,
            value: ms.toString(),
            updatedAt: ms,
          ),
        );
  } else {
    firstLaunchAt = DateTime.fromMillisecondsSinceEpoch(
      int.parse(existing.value),
      isUtc: true,
    );
  }

  final lastBackupAt = await ref.watch(lastBackupAtProvider.future);
  return BackupReminderPolicy.evaluate(
    now: now,
    firstLaunchAt: firstLaunchAt,
    lastBackupAt: lastBackupAt,
  );
});

final onboardingCompletedProvider = FutureProvider<bool>(
  (ref) => ref.watch(onboardingRepositoryProvider).isCompleted(),
);

final recentTransactionsProvider = StreamProvider<List<Transaction>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchRecent(),
);

final allTransactionsProvider = StreamProvider<List<Transaction>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(),
);

final quickPresetsProvider = StreamProvider<List<QuickPreset>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.quickPresets)
    ..where((t) => t.deletedAt.isNull())
    ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
  return query.watch();
});

final activeWalletsProvider = StreamProvider<List<Wallet>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.wallets)
    ..where((t) => t.deletedAt.isNull() & t.isArchived.equals(0))
    ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
  return query.watch();
});

final activeCategoriesProvider = StreamProvider<List<Category>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.categories)
    ..where((t) => t.deletedAt.isNull())
    ..orderBy([
      (t) => OrderingTerm.desc(t.usageCount),
      (t) => OrderingTerm.asc(t.sortOrder),
    ]);
  return query.watch();
});

final activeJarsProvider = StreamProvider<List<SavingsJar>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.savingsJars)
    ..where((t) => t.deletedAt.isNull() & t.status.equals('active'))
    ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
  return query.watch();
});

final walletBalancesProvider = FutureProvider<List<WalletBalance>>((ref) {
  // Recompute whenever transactions or wallets change.
  ref.watch(allTransactionsProvider);
  ref.watch(activeWalletsProvider);
  return ref.watch(appDatabaseProvider).getWalletBalances();
});

final jarBalancesProvider = FutureProvider<List<JarBalance>>((ref) {
  ref.watch(allTransactionsProvider);
  ref.watch(activeJarsProvider);
  return ref.watch(appDatabaseProvider).getJarBalances();
});

/// Compact savings jar progress snapshot shown on Home Overview.
final class JarProgressItem {
  const JarProgressItem({required this.jar, required this.currentAmount});

  final SavingsJar jar;
  final int currentAmount;
}

/// Snapshot powering the Home Dashboard hero card and overview sections.
final class DashboardSnapshot {
  const DashboardSnapshot({
    required this.result,
    required this.remainingDays,
    this.cycleBudget = 0,
    this.cycleSpent = 0,
    this.cycleStartDay = 1,
    this.cycleRange,
    this.jars = const [],
  });

  final DailySafeToSpendResult result;
  final int remainingDays;
  final int cycleBudget;
  final int cycleSpent;
  final int cycleStartDay;
  final BudgetCycleRange? cycleRange;
  final List<JarProgressItem> jars;
}

final dashboardSnapshotProvider = FutureProvider<DashboardSnapshot?>((
  ref,
) async {
  // Recompute whenever transactions or onboarding state change.
  ref.watch(recentTransactionsProvider);
  final completed = await ref.watch(onboardingCompletedProvider.future);
  if (!completed) return null;

  final db = ref.watch(appDatabaseProvider);
  final txRepo = ref.watch(transactionRepositoryProvider);
  final subRepo = ref.watch(subscriptionRepositoryProvider);
  final today = LocalDate.fromDateTime(DateTime.now());

  final startDaySetting =
      await (db.select(db.appSettings)
            ..where((t) => t.key.equals(OnboardingRepository.keyCycleStartDay)))
          .getSingleOrNull();
  final cycleStartDay = int.tryParse(startDaySetting?.value ?? '') ?? 1;

  final range = BudgetPeriodCalculator.forDate(
    today: today,
    cycleStartDay: cycleStartDay,
  );
  var period =
      await (db.select(db.budgetPeriods)..where(
            (t) =>
                t.startDate.equals(range.startDate.toIsoString()) &
                t.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  // Auto-rollover from the most recent budget period when entering a new cycle.
  if (period == null) {
    final latestPeriod =
        await (db.select(db.budgetPeriods)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.startDate)])
              ..limit(1))
            .getSingleOrNull();
    if (latestPeriod == null) return null;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final newId = 'bp_${range.startDate.toIsoString()}';
    await db
        .into(db.budgetPeriods)
        .insertOnConflictUpdate(
          BudgetPeriodsCompanion.insert(
            id: newId,
            startDate: range.startDate.toIsoString(),
            endDate: range.endDate.toIsoString(),
            budgetAmount: latestPeriod.budgetAmount,
            createdAt: now,
            updatedAt: now,
          ),
        );
    period = await (db.select(
      db.budgetPeriods,
    )..where((t) => t.id.equals(newId))).getSingleOrNull();
    if (period == null) return null;
  }

  // Backfill active subscriptions through cycle end and reserve fixed expenses (PRD H-06).
  await subRepo.backfillOccurrences(today: today, upToDate: range.endDate);
  final fixedExpenses = await subRepo.getCycleFixedExpenses(range);

  final summary = await txRepo.getCycleSpendingSummary(
    cycleRange: range,
    today: today,
  );
  final remainingDays = range.remainingDaysFrom(today);

  final result = DailySafeToSpendCalculator.calculate(
    DailySafeToSpendInput(
      cycleBudget: period.budgetAmount,
      remainingDays: remainingDays,
      fullCycleFixedExpenses: fixedExpenses.fullCycleFixedExpenses,
      postedFixedExpenses: fixedExpenses.postedFixedExpenses,
      priorDaysDailyExpenses: summary.priorDaysDailyExpenses,
      priorDaysPiggyDrops: summary.priorDaysPiggyDrops,
      todayDailyExpenses: summary.todayDailyExpenses,
      todayPiggyDrops: summary.todayPiggyDrops,
    ),
  );

  final activeJars =
      await (db.select(db.savingsJars)
            ..where((t) => t.deletedAt.isNull() & t.status.equals('active'))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();
  final jarBalances = await db.getJarBalances();
  final balanceByJar = {for (final b in jarBalances) b.jarId: b.currentAmount};

  final cycleSpent =
      fixedExpenses.postedFixedExpenses +
      summary.priorDaysDailyExpenses +
      summary.priorDaysPiggyDrops +
      summary.todayDailyExpenses +
      summary.todayPiggyDrops;

  return DashboardSnapshot(
    result: result,
    remainingDays: remainingDays,
    cycleBudget: period.budgetAmount,
    cycleSpent: cycleSpent,
    cycleStartDay: cycleStartDay,
    cycleRange: range,
    jars: [
      for (final jar in activeJars)
        JarProgressItem(jar: jar, currentAmount: balanceByJar[jar.id] ?? 0),
    ],
  );
});
