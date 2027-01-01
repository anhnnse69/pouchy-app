# Changelog

All notable changes to **Pouchy App** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.1] - 2027-01-01

### Added
- **Warm Organic Paper-Craft UI Redesign:** Updated `design-system/MASTER.md`, semantic palette, typography, `IconRegistry`, `PaperGrainOverlay`, `PouchyMotion` primitives, and `JarQuickDepositSheet` (#3).
- **Cross-OS Portable `.pouchy` E2EE Backup & Export (PRD H-10):** Replaced device-bound `db.copy()` with password-encrypted `POUCHY_E2EE_V1` (JSON + Gzip + PBKDF2-HMAC-SHA256 + AES-256-GCM + SHA-256 checksum), atomic 13-table snapshot restore, plain JSON export with warning, UTF-8 BOM CSV export (Excel/Sheets compatible), native OS File Picker / Share Sheet, and `last_backup_at` tracking (#4).
- **Wallet Balance Check-in Engine (PRD H-05):** `WalletCheckinPlanner`, `WalletCheckinRepository`, and `WalletCheckinSheet` comparing against ledger `real_balance`, enforcing first-check-in `adjustOnly`, 2–7 day even bundle splitting, negative-diff choices, and backdated bundle reduction (#4).
- **Subscription Occurrence Engine (PRD H-06):** `SubscriptionSchedule`, `SubscriptionRepository`, and `AddSubscriptionSheet` with deterministic occurrence IDs, day 29–31 clamping, `subscription_price_history` resolution, idempotent backfill + `auto_post`, Confirm/Skip actions, and `getCycleFixedExpenses` wired directly into `dashboardSnapshotProvider` (#4).
- **Local Security & Backup Reminders (PRD H-10):** 6-digit PIN (`PinHasher` PBKDF2-HMAC-SHA256 100k iterations + 16-byte salt), biometric unlock (`local_auth`), Forgot-PIN recovery (zero-loss biometric reset or 2-step wipe & restore), `AppSecurityGate` Privacy Blur overlay, and 7/30-day `BackupReminderPolicy` banner (#5).

### Fixed
- Disabled Kotlin incremental compilation (`kotlin.incremental=false`) in `android/gradle.properties` to prevent Windows cross-drive (`C:\` Pub Cache vs `D:\` workspace) daemon crashes (#4).

## [0.1.0] - 2027-01-01

### Added
- Account-free Onboarding flow with 3 starter personas (Student, Office 50/30/20, Freelancer), live VND formatting, quick amount chips, and cycle start day picker.
- Home Dashboard with 2-step Daily Safe-to-Spend hero card, cycle progress bar, Savings Jars overview, 1-Tap Habit Presets, and recent transactions with swipe-to-delete Undo.
- Quick Add & Edit Transaction bottom sheets with VND formatter, quick-amount shortcuts, date selection, category filtering, and accessible delete confirmation.
- Transaction History screen with full-ledger search (notes & categories) and cycle/type/category filters.
- Wallets & Savings Jars screen with ledger-derived Real / In Jars / Available balances and full 4-state handling (`loading`, `empty`, `error`, `populated`).
- Reports screen powered by `CycleReportCalculator` with actual 50/30/20 breakdown, cycle budget progress, 7-day income/expense trend chart, and category spending rankings.
- Settings screen with Light/Dark/System theme toggle, Vietnamese/English language switcher, cycle budget/start-day editor, and local `.pouchy` backup export/import.
- Master Design System (`design-system/MASTER.md`), `PRODUCT.md`, `PouchySemanticColors` theme extension, reusable core widgets, and reduced-motion-safe `PouchyMotion` primitives.
- CI/CD workflows (`.github/workflows/ci.yml`, `.github/workflows/release.yml`) for SemVer tag-based Android (APK/AAB) and iOS (IPA) packaging, release signing templates, and `tool/bump_version.dart`.
- Consolidated engineering rules (`.agents/rules/pouchy-engineering.md`) and `pouchy-release-workflow` skill.
- Acceptance & E2E tests covering `375px + 1.3x` Vietnamese typography overflow checks (Light & Dark), encrypted persistence, backup/restore, and 100% coverage on mandatory domain/data/util/database files.
