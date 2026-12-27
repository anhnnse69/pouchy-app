# Pouchy App

**Local-First personal savings, subscription, and expense notebook built with Flutter.**

> **Privacy Promise:** *Your data stays on your device. No bank linking.*

---

## Core Pillars
- **Digital Piggy Bank:** Earmarked savings jars inside wallets (`Real = Available + Reserved`), 1-tap coin drops, and end-of-day leftover sweeps.
- **Subscription & Price History:** Per-period occurrence tracking, price hike/drop history, pre-renewal & free-trial alerts, and annualized burn rate.
- **Anti-Fragmentation Daily Spending:** 1-Tap Habit Presets, per-Wallet Balance Check-in, and sub-3-second offline Vietnamese NLP Quick Add.
- **Privacy & Cross-OS Backup:** Local AES-256 encrypted SQLite (`sqlite3` + `SQLite3MultipleCiphers`), PIN/Biometrics, portable encrypted `.pouchy` files across all OSes, and opt-in Cross-OS E2EE cloud sync.

---

## Architecture & Tech Stack
- **Framework:** Flutter (Dart) — Android & iOS (Android-first release)
- **Architecture:** Feature-First Clean Architecture (`lib/core/` + `lib/features/`)
- **State & Routing:** Riverpod (`riverpod_generator`) + GoRouter
- **Local DB:** Drift (SQLite) + `sqlite3` 3.x (`SQLite3MultipleCiphers`, AES-256)
- **Localization:** `flutter_localizations` + ARB (`app_vi.arb` default, `app_en.arb`)
- **Design Docs:** Maintained in [`pouchy-docs`](https://github.com/anhnnse69/pouchy)

---

## Git Workflow & Semantic Versioning

### Branching Model
- `main` — Production-ready code only. Protected; changes enter via Pull Request.
- `develop` — Active sprint integration branch. Protected; changes enter via Pull Request.
- Working branches (from `develop`):
  - `feat/<scope>` — New features (e.g., `feat/sprint1-encrypted-db`)
  - `fix/<scope>` — Bug fixes
  - `refactor/<scope>` — Code restructuring without behavior changes
  - `chore/<scope>` — Tooling, CI, dependencies, docs

### Commit Convention
All commits follow [Conventional Commits](https://www.conventionalcommits.org/):
```text
<type>(<optional-scope>): <short imperative summary>
```
Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `perf`.

### Versioning Policy ([SemVer 2.0.0](https://semver.org/))
Tags and GitHub Releases are created **only on real release milestones** from `main`, matching `pubspec.yaml` (`MAJOR.MINOR.PATCH+BUILD`):
- `v0.1.0-alpha.1` — Internal milestone builds during Phase 1
- `v0.9.0-beta.1` — Google Play Closed Testing release
- `v1.0.0` — First public production release
- `vMAJOR.MINOR.PATCH` — `MAJOR` breaking changes, `MINOR` backward-compatible features, `PATCH` bug fixes

---

## Local Quality Checks
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
