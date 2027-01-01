# Pouchy App — AI Engineering Context (`AGENTS.md`)

**Pouchy** is a **Local-First** personal savings, subscription, and expense notebook built with **Flutter (Dart)**.
**Core Privacy Promise:** *"Your data stays on your device. No bank linking."*

---

## 1. Language & Communication Rule
- **100% English in this repository:** All code, identifiers, comments, docstrings, tests, commit messages, PR descriptions, and internal docs MUST be written in clear, concise English.
- User-facing UI text MUST NEVER be hardcoded — always place strings in `lib/l10n/app_vi.arb` (default) and `lib/l10n/app_en.arb`.

---

## 2. Core Engineering Principles (Clean, Lean, Maintainable)
- **Less Code, Higher Clarity:** Prefer simple, idiomatic Dart over speculative abstractions. Do not add wrapper classes, factories, or layers unless they earn their keep by isolating a real boundary (e.g., DB, Crypto, Cloud Adapter, Domain Calculator).
- **SOLID in Practice:**
  - **S:** Keep widgets, controllers, repositories, and domain calculators small and single-purpose (target < 150 lines per file where practical).
  - **O/D:** Depend on clean interfaces at volatile boundaries (`CloudBackupProvider`, `TransactionRepository`, `Clock`) so implementations stay swappable and testable.
  - **L/I:** Keep repository interfaces cohesive and focused per feature — avoid god-repositories.
- **Pragmatic Design Patterns:** Use **Repository**, **Use Case / Domain Service** (pure Dart), **Strategy / Adapter** (e.g., `CloudBackupProvider`), and **Value Objects** (e.g., `LocalDate`) only where they simplify testing and scaling.
- **Readable Comments:** Write concise `///` Dartdoc on public classes/methods explaining *why* and key invariants. Avoid redundant comments that merely restate obvious code.
- **Immutability & Safety:** Prefer `final` classes, `const` constructors, exhaustive `switch` expressions on sealed types/enums, and strict null safety.

---

## 3. Tech Stack & Architecture
- **UI & State:** Flutter + Riverpod (`riverpod_generator`) + GoRouter
- **Local Storage:** Drift (SQLite) + `sqlite3` 3.x with **SQLite3MultipleCiphers** (AES-256) — NEVER use deprecated `sqlcipher_flutter_libs`.
- **Architecture:** Feature-First Clean Architecture (`lib/core/` + `lib/features/<feature>/` with `domain/`, `data/`, `presentation/`).
- **Specification Source of Truth:** Always cross-check `../pouchy-docs/docs/en/` before changing financial math, DB schema, or security flows.

---

## 4. Workspace Rules & Skills (Load On-Demand)
Installed in `.agents/skills/` (see `.agents/skills/README.md`):
- **Pouchy Core (`pouchy-core`):** PRD v1.2 financial math & security invariants (Int64 money, 2-step Daily Safe-to-Spend, Drift AES-256).
- **Ponytail (`ponytail`):** Minimalist senior-dev discipline against over-engineering & YAGNI rules.
- **UI/UX Pro Max (`ui-ux-pro-max`):** Design intelligence, color palettes, typography pairings & Flutter UX guidelines.
- **Impeccable Design (`impeccable`):** Production-grade UI design system, UX audit, layout hierarchy, color strategy & accessibility checks.
- **Make Interfaces Feel Better (`make-interfaces-feel-better`):** Micro-interactions, feedback states, surface alignment, tap highlights & polish.
- **Emil Kowalski's UI Craft (`emil-design`):** Design engineering, motion timing, easing curves, gesture feedback, choreography & mobile native feel.

Also leverage the installed official **Dart and Flutter** plugin skills (`dart-run-static-analysis`, `dart-add-unit-test`, `flutter-add-widget-test`, `flutter-setup-localization`, `flutter-setup-declarative-routing`).

---

## 5. Quality & Git Hygiene
- Every change must pass: `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, and `flutter test`.
- **Never** log sensitive user financial data (balances, notes, DB keys, passphrases).
- **Never** commit, merge, tag, or push without explicit user confirmation. Follow Conventional Commits and Semantic Versioning (tags only on real release milestones).
