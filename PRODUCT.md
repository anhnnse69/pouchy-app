# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Young professionals, university students, and freelancers (Gen Z and Millennials in Vietnam first, expanding globally) who want to know how much they can safely spend today without spreadsheet fatigue or anxiety. They typically log coffee, meals, rides, and bills on the go with one hand and refuse to hand over bank credentials or SMS permissions to third-party apps.

## Product Purpose

Pouchy is a **Local-First personal savings, subscription, and expense notebook** built with Flutter for Android and iOS. It exists to turn daily money tracking into a calm, 3–5 second habit and give an immediate, honest answer to *"How much can I safely spend today?"* Success means users can set up in under 30 seconds, log daily expenses in 1–3 taps, keep real vs. earmarked jar balances accurate, and safely move their encrypted data across devices without ever creating an account.

## Positioning

- **Core Privacy Promise:** *"Your data stays on your device. No bank linking."* (Never claim "Air-Gapped"; always communicate local-first responsibility honestly.)
- **2-Step Daily Safe-to-Spend:** Computes a calm daily allowance from the current budget cycle, fixed obligations, prior spending, and intraday activity — distinguishing *Over Today*, *Projected Over Cycle*, and *Actually Over Cycle*.
- **Earmarked Wallets & Jars:** Separates `realBalance`, `reservedInJars`, and `availableBalance`, derived strictly from the transaction ledger so savings goals never distort real cash on hand.

## Operating Context

- **Environment:** Mobile-first, 100% offline-capable daily use (commute, cafés, checkout counters) across Android and iOS.
- **Localization:** Vietnamese (`vi`, default) and English (`en`), with VND (`1 đ` integer minor units) as the primary currency format.
- **Rituals:** 10–30 second account-free onboarding (Student, Office Worker 50/30/20, Freelancer), 1-tap habit presets, quick bottom-sheet entry, periodic wallet balance check-ins, and manual encrypted `.pouchy` local backup/restore via OS File Picker / Share Sheet.

## Capabilities and Constraints

- **Confirmed Architecture:** Flutter + Riverpod + GoRouter + Drift (SQLite) with `sqlite3` 3.x and **SQLite3MultipleCiphers (AES-256)**; device-only encryption key stored in Android Keystore / iOS Keychain; OS cloud auto-backup explicitly disabled on Android and iOS.
- **Financial Invariants (PRD v1.2):**
  - All monetary values are `int` (`int64` minor units); never `double`.
  - Calendar dates (`YYYY-MM-DD`) are local strings (`LocalDate`); event timestamps are UTC epoch milliseconds.
  - Wallet and Savings Jar balances are always derived from the ledger (no cached `current_amount`).
  - Multi-table writes (onboarding, check-in, goal spend, backup import) execute atomically inside database transactions.
  - Soft-deletes (`deleted_at`) power 5-second Undo Snackbars and safe ledger history.
- **Hard Constraints:** No mandatory login, no bank scraping, no SMS reading, no logging of sensitive user financial data (balances, notes, DB keys, passphrases), and no hardcoded user-facing UI strings (all copy must live in `lib/l10n/app_vi.arb` and `lib/l10n/app_en.arb`).
- **Currently Undecided / Future Scope:** Optional zero-knowledge cloud sync (Google Drive / iCloud) in later milestones; multi-currency conversion beyond VND.

## Brand Commitments

- **Name:** Pouchy
- **Voice:** Calm, encouraging, concise, non-judgmental — financial clarity without scolding or guilt.
- **Mascot Asset:** `assets/images/pouchy_logo.png` rendered via `PouchyAvatar`.
- **Visual Anchor Constraint:** Deep Teal primary identity with Light and Dark mode support; avoid default purple/pink gradients.

## Evidence on Hand

- Production Flutter codebase in `lib/` (Splash, Onboarding, Home Dashboard, Quick Add, Transaction History, Wallets & Jars, Reports, Settings, encrypted Drift schema v1.2, and unit/widget tests in `test/`).
- Specification source of truth in `../pouchy-docs/docs/en/` (PRD v1.2, Appendix A test vectors T1–T10, Schema v1.2).
- App mascot and launcher icon asset at `assets/images/pouchy_logo.png`.
- **Not on hand (do not fabricate):** App Store reviews, user testimonials, or live analytics telemetry.

## Product Principles

1. **3–5 Second Logging:** Every common action (1-tap preset, Quick Add, edit, undo) minimizes taps and stays within comfortable thumb reach.
2. **Ledger Truth Over Shortcuts:** Balances, budget cycles, and reports are always computed from real ledger records — never mocked or hardcoded ratios.
3. **Calm Clarity Over Anxiety:** Surface actionable numbers (Safe-to-Spend today, remaining cycle days, clear overspend state) with Privacy Mode masking one tap away.
4. **Local-First Sovereignty:** Users own their encrypted data on-device and can export/import portable, password-protected `.pouchy` backups across Android and iOS at any time.

## Accessibility & Inclusion

- **Contrast:** WCAG AA minimum (`>= 4.5:1` normal text, `>= 3:1` large text and UI components) in both Light and Dark modes.
- **Touch & Motor:** Minimum `48 × 48 dp` interactive touch targets across all screens.
- **Typography & Screen Readers:** Crisp Vietnamese diacritics with `tabularFigures` on all money values, dynamic text scaling support, and explicit `Semantics` / tooltips on icon-only actions for TalkBack and VoiceOver.
