---
name: pouchy-core
description: >-
  Pouchy project architecture (Feature-First Clean Architecture with Flutter,
  Riverpod, GoRouter, Drift) and non-negotiable PRD v1.2 financial & security
  invariants (int64 money, 2-step Daily Safe-to-Spend, Earmarked Jars,
  Check-in, Subscriptions, SQLite3MultipleCiphers, Cross-OS Backup).
---

# Pouchy Core — Architecture & Financial Invariants

## 1. Lean Feature-First Architecture
```text
lib/
├── core/                  # database/, router/, theme/, utils/, widgets/
└── features/<feature>/    # domain/ (pure Dart) · data/ (Drift/platform) · presentation/ (UI/Riverpod)
```
- Omit any layer a feature does not need. Never write single-line pass-through UseCases.
- Expose reactive `Stream`s from Drift DAOs and consume via Riverpod `StreamProvider`.
- Wrap multi-table writes (`Complete Goal & Spend`, `Wallet Check-in`, `Backup Import`) in `db.transaction`.
- Inject `Clock` into all calculators/engines for deterministic unit tests; use `NativeDatabase.memory()` for DAO & migration tests.
- Isolate Cross-OS services behind clean interfaces in `domain/` (e.g., `CloudBackupProvider`).

## 2. Non-Negotiable Financial Invariants (PRD v1.2)
- **Money:** Always `int` (`int64` minor units: VND = `1 đ`). Never `double`/`float`.
- **Dates:** Calendar dates (`start_date`, `end_date`, `due_date`, `effective_from`, `trial_ends_at`) are local `YYYY-MM-DD` strings (`LocalDate`). Event timestamps (`occurred_at`, `created_at`, `updated_at`, `deleted_at`) are UTC epoch ms (`int`).
- **2-Step Daily Safe-to-Spend (H-01):**
  - Step 1 (Start of day): `pool = cycleBudget - fullCycleFixedExpenses - priorDaysDailyExpenses - priorDaysPiggyDrops`; `dailyLimit = pool <= 0 ? 0 : pool ~/ remainingDays` (`remainingDays >= 1`).
  - Step 2 (Intraday): `safeToSpendToday = dailyLimit - todayDailyExpenses - todayPiggyDrops`.
  - Must pass all 10 Appendix A tests (`T1–T10`) and distinguish **Over Today**, **Projected Over Cycle**, and **Actually Over Cycle**.
- **Earmarked Wallets & Jars (D1, H-02–H-04):**
  - `realBalance = availableBalance + reservedInJars` — both derived from the ledger (never cache `savings_jars.current_amount`).
  - `jar_deposit` is excluded from Expense reports, but deducts from budget when `counts_toward_budget == 1`.
  - Goal spending uses `jar_funded_amount` (`0 <= jar_funded_amount <= amount`): budgets deduct only `amount - jar_funded_amount`.
- **Check-in, Subscriptions & Budget Periods (H-05–H-07):**
  - Check-in compares against `realBalance`, uses `balance_checkpoints` + `adjust_in`/`adjust_out`.
  - Subscriptions track per-period `subscription_occurrences` (deterministic UUID v5, partial unique index `WHERE deleted_at IS NULL`); overdue `pending` bills stay in fixed expenses.
  - Historical budgets live in `budget_periods` (not overwritten in `app_settings`).

## 3. Security & Cross-OS Backup (H-08, H-10, H-11)
- Encrypt SQLite with **`sqlite3` 3.x + SQLite3MultipleCiphers (AES-256)** — never `sqlcipher_flutter_libs`.
- Disable OS Auto-Backup for DB & device keys on **both Android & iOS**.
- Free Cross-OS password-encrypted `.pouchy` export/import via native File Picker / Share Sheet; atomic import with pre-import rollback snapshot.
- Honest privacy copy: *"Your data stays on your device. No bank linking."* (never claim "Air-Gapped").
