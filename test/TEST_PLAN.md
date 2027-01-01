# Pouchy App — Test Plan & Coverage Policy

This test plan maps every requirement from `pouchy-docs` (PRD v1.2 & Architecture v1.2) to automated tests and defines our strict, pragmatic coverage policy.

---

## 1. Coverage Policy (Quality Over Vanity Metrics)

| Tier | Scope | Target | Rationale |
| --- | --- | :---: | --- |
| **Mandatory 100%** | `lib/core/utils/**`, `lib/core/database/**`, `lib/features/**/domain/**`, `lib/features/**/data/**` | **100.0%** | Money math, date clamping, encryption, repositories, and ledger queries must have zero untested branches. |
| **Tracked** | `lib/core/providers/**`, `lib/core/widgets/**`, `lib/core/router/**`, `lib/app.dart` | High (smoke + interaction) | Verified via focused widget tests (e.g., Privacy Mode toggle, tab shell). |
| **Excluded** | `*.g.dart`, `lib/l10n/app_localizations*.dart`, `lib/main.dart`, `lib/core/database/tables.dart` (compile-time Drift schema DSL), `lib/core/theme/**`, platform storage adapters (`// coverage:ignore-start`) | Excluded | Generated code, compile-time DSL declarations, pure theme constants, and thin OS bindings should never be padded with brittle mocks. |

Run locally:
```bash
flutter test --coverage --reporter expanded
dart run tool/check_coverage.dart
```

---

## 2. Requirement-to-Test Traceability Matrix

| PRD / Arch Ref | Requirement | Test File | Key Cases Verified |
| --- | --- | --- | --- |
| **H-01, H-02, H-04** | Two-step Daily Safe-to-Spend formula, budget-counted piggy drops, `jar_funded_amount`, 3 over-budget states | `test/features/dashboard/domain/daily_safe_to_spend_test.dart` | All 10 Appendix A cases (**T1, T2, T3a, T3b, T4, T5a, T5b, T6a, T6b, T7, T8, T9, T10**), `overCycle` vs `projectedOverCycle` vs `overToday`, invalid `remainingDays < 1`. |
| **H-03, D1** | Earmarked Wallets & Jars (`realBalance = availableBalance + reservedInJars`, ledger-derived jar balances) | `test/core/database/app_database_test.dart` | Income, expense, transfer, `adjust_in`/`adjust_out`, `jar_deposit`/`jar_withdraw`, soft-delete exclusion. |
| **H-06, H-07** | Local `YYYY-MM-DD` dates, day 29–31 clamping, partial unique indexes (`WHERE deleted_at IS NULL`) | `test/core/utils/local_date_test.dart`, `test/core/database/app_database_test.dart` | ISO parse/format, leap year clamping (`Feb 28/29`, `Apr 30`), inclusive payday cycle diff (`30 days`), re-inserting soft-deleted `budget_periods` / `subscription_occurrences`. |
| **H-08** | AES-256 SQLite encryption (`sqlite3` 3.x + `SQLite3MultipleCiphers`) | `test/core/database/app_database_test.dart`, `test/core/database/db_key_store_test.dart` | Real file DB encrypted with 256-bit key: wrong key fails, unencrypted open fails, correct key reopens & reads data; invalid hex key rejected; 256-bit key generator format & randomness. |
| **PRD Sec 2 & H-07** | Budget cycle ranges (`1..31`, day 29–31 clamping, transitional cycle on start-day change) & Account-free Onboarding (3 templates, 50/30/20 split, atomic seed) | `test/features/budgets/domain/budget_period_calculator_test.dart`, `test/features/onboarding/domain/starter_template_test.dart`, `test/features/onboarding/data/onboarding_repository_test.dart`, `test/features/onboarding/presentation/onboarding_screen_test.dart` | Payday cycle 25th (`30 days`), Feb 28/29 clamping, year wrap Dec→Jan, transitional end date, 50/30/20 exact integer sum, system `"Sinh hoạt (gộp)"` seeded in all 3 templates, atomic DB seed & UI onboarding flow. |
| **PRD Sec 3.4, H-02, H-04** | Transactions CRUD, 1-Tap Presets, Soft-Delete/Undo & Cycle Spending Summary (`jar_funded_amount`, `counts_toward_budget`) | `test/features/transactions/data/transaction_repository_test.dart`, `test/widget_test.dart` | Atomic insert + `usage_count` increment, `logFromPreset` (expense & `piggy_drop`), input validation, soft-delete + restore, prior/today cycle split excluding out-of-cycle & non-budget jar deposits. |
| **Core Formatting & Privacy** | Integer-only VND formatting & Privacy Eye masking | `test/core/utils/money_format_test.dart`, `test/widget_test.dart` | Zero, positive, negative, large `int64` formatting; toggling Privacy Eye masks `AmountText` to `•••••• đ`. |
