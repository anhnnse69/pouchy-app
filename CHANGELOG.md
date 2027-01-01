# Changelog

All notable changes to **Pouchy App** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
