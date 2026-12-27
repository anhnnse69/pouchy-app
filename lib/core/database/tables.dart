// coverage:ignore-file
// Pure compile-time Drift schema DSL; table getters are consumed by drift_dev
// codegen and never executed at runtime.

import 'package:drift/drift.dart';

/// Drift table definitions matching `pouchy-docs` Schema v1.2.
///
/// Conventions:
/// - Monetary amounts are always positive `int` (`int64` minor units).
/// - Calendar dates (`startDate`, `endDate`, `dueDate`, `effectiveFrom`,
///   `trialEndsAt`, `deadlineDate`) are local `YYYY-MM-DD` strings.
/// - Event timestamps (`occurredAt`, `createdAt`, `updatedAt`, `deletedAt`)
///   are UTC epoch milliseconds.

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

class Wallets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  TextColumn get currencyCode => text().withDefault(const Constant('VND'))();
  TextColumn get iconKey => text()();
  TextColumn get colorHex => text()();
  IntColumn get includeInTotal => integer().withDefault(const Constant(1))();
  IntColumn get isArchived => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Savings jars store no cached `current_amount`; balances are derived from the
/// ledger just like wallets (PRD H-03).
class SavingsJars extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get targetAmount => integer()();
  TextColumn get deadlineDate => text().nullable()();
  TextColumn get iconKey => text()();
  TextColumn get colorHex => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get iconKey => text()();
  TextColumn get colorHex => text()();
  TextColumn get groupTag => text().withDefault(const Constant('other'))();
  IntColumn get isSystem => integer().withDefault(const Constant(0))();
  IntColumn get usageCount => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class BudgetPeriods extends Table {
  TextColumn get id => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  IntColumn get budgetAmount => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CategoryBudgets extends Table {
  TextColumn get id => text()();
  TextColumn get budgetPeriodId => text().references(BudgetPeriods, #id)();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get limitAmount => integer()();
  IntColumn get alertThresholdPct =>
      integer().withDefault(const Constant(80))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class BalanceCheckpoints extends Table {
  TextColumn get id => text()();
  TextColumn get walletId => text().references(Wallets, #id)();
  IntColumn get checkedAt => integer()();
  IntColumn get ledgerRealBalance => integer()();
  IntColumn get reportedBalance => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Subscriptions extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get providerKey => text().nullable()();
  TextColumn get type => text()();
  IntColumn get currentAmount => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('VND'))();
  TextColumn get walletId => text().references(Wallets, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get jarId => text().nullable().references(SavingsJars, #id)();
  TextColumn get billingCycle => text()();
  IntColumn get intervalValue => integer().withDefault(const Constant(1))();
  IntColumn get billingDay => integer().nullable()();
  TextColumn get trialEndsAt => text().nullable()();
  TextColumn get remindDaysBefore =>
      text().withDefault(const Constant('3,1'))();
  TextColumn get executionMode => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SubscriptionPriceHistory extends Table {
  TextColumn get id => text()();
  TextColumn get subscriptionId => text().references(Subscriptions, #id)();
  IntColumn get oldAmount => integer().nullable()();
  IntColumn get newAmount => integer()();
  TextColumn get effectiveFrom => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SubscriptionOccurrences extends Table {
  TextColumn get id => text()();
  TextColumn get subscriptionId => text().references(Subscriptions, #id)();
  TextColumn get dueDate => text()();
  IntColumn get expectedAmount => integer()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get transactionId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class QuickPresets extends Table {
  TextColumn get id => text()();
  TextColumn get label => text()();
  IntColumn get amount => integer()();
  TextColumn get type => text()();
  TextColumn get walletId => text().references(Wallets, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get jarId => text().nullable().references(SavingsJars, #id)();
  IntColumn get countsTowardBudget =>
      integer().withDefault(const Constant(1))();
  TextColumn get iconKey => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  IntColumn get jarFundedAmount => integer().withDefault(const Constant(0))();
  IntColumn get countsTowardBudget =>
      integer().withDefault(const Constant(0))();
  TextColumn get currencyCode => text().withDefault(const Constant('VND'))();
  TextColumn get walletId => text().references(Wallets, #id)();
  TextColumn get toWalletId => text().nullable().references(Wallets, #id)();
  TextColumn get jarId => text().nullable().references(SavingsJars, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get checkpointId =>
      text().nullable().references(BalanceCheckpoints, #id)();
  TextColumn get subscriptionOccurrenceId =>
      text().nullable().references(SubscriptionOccurrences, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get occurredAt => integer()();
  TextColumn get entryMode => text().withDefault(const Constant('itemized'))();
  TextColumn get inputSource => text().withDefault(const Constant('manual'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class NlpKeywordRules extends Table {
  TextColumn get id => text()();
  TextColumn get keyword => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get txType => text()();
  IntColumn get weight => integer().withDefault(const Constant(10))();
  IntColumn get isUserLearned => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
