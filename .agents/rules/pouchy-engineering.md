# Pouchy Engineering & UI Rules

Always follow these rules for every code change, UI update, bug fix, and new feature in `pouchy-app`.

---

## 1. Code Formatting & Quality Gates

Every change MUST pass all three checks before finishing:

1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze` (zero errors, zero warnings, zero info lints)
3. `flutter test` (all unit, DAO, widget, and acceptance tests pass)

Formatting conventions:
- Follow standard `dart format` (80-char line width, trailing commas on multi-line widget/argument lists).
- Group imports in order: `dart:` -> `package:` -> relative imports, separated by a blank line.
- Keep files focused and single-purpose (target `< 250` lines per file; split private sub-widgets cleanly when a screen grows).
- Prefer `const` constructors, `final` classes, `abstract final class` for pure static namespaces, and `ValueKey(id)` on dynamic list items.

---

## 2. Coding Standards & Architecture

### 2.1 Lean Feature-First Clean Architecture
- Organize code under `lib/core/` (shared database, router, theme, utils, reusable widgets) and `lib/features/<feature>/` (`domain/`, `data/`, `presentation/`).
- Omit any layer a feature does not need. Never create single-line pass-through UseCases, speculative abstractions, or unused config flags.
- Always reuse existing project helpers, repositories, and widgets before writing new ones. Never add a new pub package for logic that fits in a few clean lines of Dart.

### 2.2 Non-Negotiable Financial & Security Invariants (PRD v1.2)
- **Money:** Always `int` (`int64` minor units, e.g., VND = `1 đ`). Never use `double` or `float` for monetary math.
- **Dates:** Calendar dates (`startDate`, `endDate`, `dueDate`, `deadlineDate`) are local `YYYY-MM-DD` strings via `LocalDate`. Event timestamps (`occurredAt`, `createdAt`, `updatedAt`, `deletedAt`) are UTC epoch milliseconds (`int`).
- **Ledger Truth:** Wallet balances (`realBalance = availableBalance + reservedInJars`) and Savings Jar balances are always derived from `transactions` — never cache `current_amount`.
- **Transactions & Soft-Delete:** Wrap multi-table writes in `db.transaction(...)`. Soft-delete user records via `deletedAt` to preserve 5-second Undo and sync tombstones.
- **Privacy & Security:** Keep SQLite encrypted with `sqlite3` 3.x + SQLite3MultipleCiphers (AES-256) and device-only keys in `DbKeyStore`. Never log balances, notes, DB keys, or passphrases. Never add bank linking or SMS reading.
- **Haptics:** Trigger `HapticFeedback.*` with `unawaited(...)` so platform channels never block local DB writes or widget tests.

### 2.3 Comments & Documentation
- **100% English in repository:** All identifiers, comments, Dartdoc, tests, commit messages, and internal docs MUST be written in clear, concise English.
- Write concise `///` Dartdoc on public classes, repositories, calculators, and non-obvious methods explaining **why** and key invariants (reference PRD rules when relevant, e.g., `PRD H-03`).
- Avoid redundant comments that merely restate obvious code (`// increment counter`).
- Leave zero commented-out dead code.
- Document intentional trade-offs with: `// shortcut: <known limit>, <when to upgrade>`.

---

## 3. Multi-Language & Localization (l10n)

- **Zero hardcoded user-facing UI text** in `lib/`. Every visible label, title, button, tooltip, validation error, empty state, dialog, and snackbar message MUST come from `AppLocalizations.of(context)!`.
- Maintain both ARB files in lockstep:
  - `lib/l10n/app_vi.arb` (Vietnamese — default locale)
  - `lib/l10n/app_en.arb` (English — include `@key` placeholder metadata for every parameterized string)
- After editing ARB files, always run `flutter gen-l10n` before running `flutter analyze` or `flutter test`.
- **Key naming convention:** `camelCase` prefixed by feature/domain (`<feature><Section><Role>`), e.g., `homeCycleProgress`, `txDateToday`, `settingsExportSuccess`, `validationInvalidAmount`.
- **Vietnamese typography safety:** Keep line-height between `1.35` and `1.5` so stacked Vietnamese diacritics (`ế`, `ộ`, `ử`, `ẵ`) never clip. Always apply `FontFeature.tabularFigures()` to every VND amount.

---

## 4. Layouts, Design System & UI Craft

Always align with `design-system/MASTER.md` and `PRODUCT.md` (`adaptive` Android & iOS).

### 4.1 Theming & Tokens
- Never hardcode hex colors (`Color(0xFF...)`) or ad-hoc `TextStyle(fontSize: ...)` inside feature screens.
- Read all colors from `Theme.of(context).colorScheme` and `PouchySemanticColors.of(context)` (`needs`, `wants`, `savings`, `income`, `warning`, `danger`, hero gradients).
- Read all typography from `Theme.of(context).textTheme`.
- Maintain WCAG AA contrast (`>= 4.5:1` for normal text, `>= 3:1` for large text and UI controls) in both Light Mode and Dark Mode. Never rely on color alone — pair status/chart colors with labels or icons.

### 4.2 Reusable Core Widgets (Use First)
- Money display & input: `AmountText`, `VndCurrencyField`, `QuickActionChips`
- Buttons & cards: `PouchyPrimaryButton`, `PouchySelectionCard`, `SectionHeader`
- Async states: `PouchyLoadingView`, `PouchyErrorView`, `EmptyStateView`
- Brand & motion: `PouchyAvatar`, `PouchyMotion`, `PouchyPressable`, `PouchyAnimatedProgressBar`

### 4.3 Native Mobile Ergonomics & Overflow Prevention
- **Spacing & Radii:** Use the `4/8dp` spacing grid (`SizedBox`, never empty `Container`s) and concentric border radii (`outerRadius = innerRadius + padding`, e.g., `20dp` outer with `12dp` padding -> `8dp` inner).
- **Touch Targets:** Minimum `48 x 48 dp` for every interactive control; use a single unified Material Icons set (`Icons.*_outlined` default, filled `Icons.*` selected; never use emojis as UI icons).
- **Safe Areas & Keyboard:** Wrap bottom sheets and sticky CTAs in `SafeArea` and pad bottom with `MediaQuery.viewInsetsOf(context).bottom`. Keep `96dp` bottom list padding on shell tabs to clear the FAB.
- **Zero Overflow Guarantee:** Every `Row` with dynamic text MUST use `Expanded` / `Flexible` with `TextOverflow.ellipsis` (or `Wrap` / `FittedBox(fit: BoxFit.scaleDown)` for tight segmented labels) so every screen renders cleanly at `375px` width with `1.3x` system text scaling.
- **Navigation & Surfaces:**
  - Tab screens inside `_PouchyShell` MUST NOT wrap themselves in a second `Scaffold(appBar: ...)`.
  - Use `context.push(...)` for secondary screens so Android System Back returns naturally; use `context.go(...)` only for root transitions or tab switches.
  - Use `BottomSheet` for forms/pickers, `SnackBar` (with Undo) for transient feedback, and `AlertDialog` only for destructive confirmations.
- **4 Mandatory Screen States:** Every data-driven screen MUST explicitly handle `loading`, `empty`, `error` (with retry), and `populated`.
- **Motion & Performance:** Keep UI transitions `140–240ms` with `Curves.easeOutCubic`, resolve durations via `PouchyMotion.resolve(context, ...)` to respect `MediaQuery.disableAnimationsOf(context)`, isolate frequent Riverpod rebuilds in small `ConsumerWidget`s, and use `ListView.builder` + `RepaintBoundary` where appropriate.

---

## 5. How to Add Future Features

Follow this sequence whenever building a new feature (e.g., Jar Deposit/Withdraw, Wallet Check-in, Subscriptions, Password-Encrypted `.pouchy` Backup):

1. **Verify Spec:** Cross-check `../pouchy-docs/docs/en/` (PRD v1.2 & Schema v1.2) and `PRODUCT.md` before changing financial math, DB tables, or security flows.
2. **Domain Layer (`lib/features/<feature>/domain/`):**
   - Implement pure-Dart calculators, value objects, and validation with `int` money and injected `Clock` (no Flutter or Drift imports).
   - Write deterministic unit tests in `test/features/<feature>/domain/`.
3. **Data Layer (`lib/features/<feature>/data/`):**
   - Add cohesive repository/DAO methods using Drift; wrap multi-table writes in `db.transaction`.
   - If modifying `tables.dart`, bump `AppDatabase.schemaVersion`, write an explicit migration in `AppDatabase.migration`, run `dart run build_runner build --delete-conflicting-outputs`, and add a `NativeDatabase.memory()` test.
4. **Providers & Routing (`lib/core/`):**
   - Wire reactive `StreamProvider` / `FutureProvider` in `lib/core/database/database_provider.dart` (or feature-local provider).
   - Register new routes in `lib/core/router/app_router.dart` (keep bottom navigation <= 5 tabs).
5. **Localization & Presentation (`lib/l10n/` & `presentation/`):**
   - Add all new copy to `app_vi.arb` and `app_en.arb`, then run `flutter gen-l10n`.
   - Build screens using core theme tokens and reusable widgets, covering all 4 states (`loading`, `empty`, `error`, `populated`), Light/Dark mode, and accessibility (`Semantics` / non-swipe button alternatives).
6. **Test & Verify:**
   - Add unit/widget tests (and include new screens in `test/acceptance_e2e_test.dart` for `375px + 1.3x` Light/Dark overflow verification).
   - Run `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, and `flutter test`.
