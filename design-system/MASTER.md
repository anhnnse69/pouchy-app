# Pouchy Master Design System

> **Stack:** Flutter (Material 3, adaptive Android & iOS)  
> **Style Direction:** Clean, Tactile Neo-Fintech (Gen Z & Young Professionals)  
> **Core Principle:** **"Speed & Calm"** — Log any expense in 3–5 seconds with zero cognitive friction, and read daily financial health at a glance without anxiety.

---

## 1. Color System & Semantic Tokens

Pouchy anchors its identity on **Deep Teal** paired with a crisp **Mint** accent and layered neutral surfaces. Default purple/pink gradients are strictly avoided. Gradients are restrained and reserved solely for the Home **Daily Safe-to-Spend** hero card and Splash background.

### 1.1 Surface & Brand Hierarchy

#### Light Mode (`Brightness.light`)
| Semantic Token | Hex | Flutter Mapping | Contrast / Notes |
|---|---|---|---|
| `primary` (Deep Teal) | `#124B5B` | `colorScheme.primary` | 9.2:1 on `#FFFFFF` / 8.8:1 on `#F5F9F7` |
| `onPrimary` | `#FFFFFF` | `colorScheme.onPrimary` | Primary CTA text & icons |
| `primaryContainer` | `#D7F2E8` | `colorScheme.primaryContainer` | Tinted chips, active nav indicator |
| `onPrimaryContainer` | `#0B333E` | `colorScheme.onPrimaryContainer` | 12.1:1 on `primaryContainer` |
| `secondary` (Fresh Mint) | `#2FA87C` | `colorScheme.secondary` | Secondary accents & positive progress |
| `onSecondary` | `#FFFFFF` | `colorScheme.onSecondary` | — |
| `surface` (App Background) | `#F5F9F7` | `colorScheme.surface` | Level 0 scaffold canvas |
| `surfaceContainerLowest` | `#FFFFFF` | `colorScheme.surfaceContainerLowest` | Level 1 cards & input fields |
| `surfaceContainerLow` | `#EEF5F2` | `colorScheme.surfaceContainerLow` | Level 2 subtle grouped containers |
| `surfaceContainerHigh` | `#E3EEE9` | `colorScheme.surfaceContainerHigh` | Level 3 pressed states & segmented tracks |
| `onSurface` (Primary Text) | `#102A33` | `colorScheme.onSurface` | 14.3:1 on `#FFFFFF` |
| `onSurfaceVariant` (Secondary Text) | `#4A6570` | `colorScheme.onSurfaceVariant` | 6.1:1 on `#FFFFFF` (WCAG AA+) |
| `outlineVariant` (Border/Divider) | `#D8E4E8` | `colorScheme.outlineVariant` | 1dp crisp card & divider borders |

#### Dark Mode (`Brightness.dark`)
| Semantic Token | Hex | Flutter Mapping | Contrast / Notes |
|---|---|---|---|
| `primary` (Mint Teal) | `#5CD6A0` | `colorScheme.primary` | 10.6:1 on `#0D171A` |
| `onPrimary` | `#08241C` | `colorScheme.onPrimary` | High-contrast dark ink on Mint |
| `primaryContainer` | `#163A43` | `colorScheme.primaryContainer` | Tinted chips, active nav indicator |
| `onPrimaryContainer` | `#C7F7E1` | `colorScheme.onPrimaryContainer` | 11.4:1 on `primaryContainer` |
| `secondary` (Soft Mint) | `#7EE5B5` | `colorScheme.secondary` | Secondary accents |
| `onSecondary` | `#0B221B` | `colorScheme.onSecondary` | — |
| `surface` (App Background) | `#0D171A` | `colorScheme.surface` | Level 0 deep obsidian teal canvas |
| `surfaceContainerLowest` | `#142227` | `colorScheme.surfaceContainerLowest` | Level 1 cards & input fields |
| `surfaceContainerLow` | `#1B2C32` | `colorScheme.surfaceContainerLow` | Level 2 subtle grouped containers |
| `surfaceContainerHigh` | `#233840` | `colorScheme.surfaceContainerHigh` | Level 3 pressed states & sheets |
| `onSurface` (Primary Text) | `#ECF6F3` | `colorScheme.onSurface` | 15.6:1 on `#0D171A` |
| `onSurfaceVariant` (Secondary Text) | `#93ADB6` | `colorScheme.onSurfaceVariant` | 7.6:1 on `#0D171A` (WCAG AA+) |
| `outlineVariant` (Border/Divider) | `#243940` | `colorScheme.outlineVariant` | 1dp subtle dark card borders |

### 1.2 Financial Intent & 50/30/20 Bucket Accents

Expose these via a custom `ThemeExtension<PouchySemanticColors>` so widgets never hardcode hex values.

| Bucket / Financial Status | Light Text / Icon | Light Fill / Container | Dark Text / Icon | Dark Fill / Container | Usage |
|---|---|---|---|---|---|
| **Needs (Thiết yếu)** | `#124B5B` | `#E0F2F1` | `#5CD6A0` | `#143533` | Rent, groceries, utilities, essential bills |
| **Wants (Mong muốn)** | `#B45309` | `#FEF3C7` | `#FBBF24` | `#3A2C12` | Dining out, coffee, entertainment, shopping |
| **Savings / Jars (Tiết kiệm)** | `#0369A1` | `#E0F2FE` | `#38BDF8` | `#122E40` | Savings jars, emergency fund, piggy drops |
| **Income / Cash In** | `#047857` | `#D1FAE5` | `#34D399` | `#103329` | Salary, project income, wallet top-ups |
| **Warning / Projected Over** | `#B45309` | `#FEF3C7` | `#FBBF24` | `#3A2C12` | Over today or projected over cycle |
| **Danger / Overspend** | `#C81E1E` | `#FEE2E2` | `#FF7676` | `#3D1A1D` | Over cycle budget, destructive delete actions |

> **Contrast Rule:** All normal text tokens (`14sp`–`16sp`) maintain **>= 4.5:1** contrast against their paired surface/container. Never rely on color alone — pair every status with an icon and explicit label.

---

## 2. Typography & Vietnamese Diacritics

Pouchy uses **Inter** (with system fallback `Roboto` on Android / `SF Pro` on iOS) for crisp Vietnamese stacked diacritics (`ế`, `ộ`, `ử`, `ẵ`) and clean neo-fintech legibility.

### 2.1 Mandatory Rules
- **Tabular Figures:** Every VND amount (`AmountText`, inputs, charts, KPI cards) **MUST** apply `fontFeatures: const [FontFeature.tabularFigures()]` to prevent horizontal jitter during live updates or typing.
- **Line-Height Safety:** Use line-height ratios of `1.35`–`1.5` so stacked Vietnamese accents never clip in single-line lists or chips.
- **Dynamic Type:** Never hardcode fixed heights on text containers; allow `MediaQuery.textScalerOf(context)` scaling without overflow.

### 2.2 Type Scale (`TextTheme`)

| Token | Size / Height | Weight | Tracking | Usage |
|---|---|---|---|---|
| `displaySmall` | 34sp / 42sp (1.24) | 800 | -0.8 | Hero Daily Safe-to-Spend VND figure |
| `headlineMedium` | 24sp / 32sp (1.33) | 700 | -0.4 | Onboarding title, modal hero headers |
| `titleLarge` | 20sp / 28sp (1.40) | 700 | -0.2 | AppBar titles, BottomSheet headers |
| `titleMedium` | 16sp / 24sp (1.50) | 600 | 0 | Card titles, wallet names, section headers |
| `titleSmall` | 14sp / 20sp (1.43) | 600 | 0 | Transaction amounts, list titles |
| `bodyLarge` | 16sp / 24sp (1.50) | 400 | 0 | Form inputs, primary body copy |
| `bodyMedium` | 14sp / 21sp (1.50) | 400 | 0 | List subtitles, empty state descriptions |
| `bodySmall` | 12sp / 18sp (1.50) | 400 | 0.1 | Timestamps, helper text, metadata |
| `labelLarge` | 14sp / 20sp (1.43) | 600 | 0.1 | Primary/secondary buttons, filter chips |
| `labelSmall` | 11sp / 16sp (1.45) | 600 | 0.2 | Status pills, metric captions |

---

## 3. Spacing, Layout & Touch Targets

Pouchy enforces a strict **4dp / 8dp spatial grid** using `SizedBox` (never empty `Container`s):

| Token | Value | Usage |
|---|---|---|
| `spaceXs` | `4dp` | Icon-to-label gap, tight stacked caption gap |
| `spaceSm` | `8dp` | Chip spacing, list card vertical margin, small gaps |
| `spaceMd` | `12dp` | Compact card inner padding, form field vertical gap |
| `spaceLg` | `16dp` | Screen horizontal margins, standard card padding |
| `spaceXl` | `20dp` | Section breaks, hero card padding, bottom sheet horizontal padding |
| `space2xl` | `24dp` | Modal top/bottom padding, major group separation |
| `spaceFabClearance` | `96dp` | Bottom scroll padding on all tab `ListView`s to clear the FAB |

### Touch Targets & Ergonomics
- **Minimum Touch Target:** `48 × 48 dp` for every tappable control (`IconButton`, `Chip`, `ListTile`, `FilledButton`, `OutlinedButton`).
- **Thumb-Zone Priority:** Primary actions (Quick Add FAB, bottom sheets, sticky bottom CTAs, amount shortcut chips) live in the lower half of the screen for 3–5 second one-handed logging.
- **Safe Areas:** Always wrap sheets and sticky bottom bars in `SafeArea` + `MediaQuery.viewInsetsOf(context).bottom`.

---

## 4. Border Radius & Elevation

Pouchy uses **flat, bordered surfaces** (`elevation: 0` + `1dp` `outlineVariant` border) for crisp visual separation in both Light and Dark modes.

| Component | Radius | Border / Shadow |
|---|---|---|
| Buttons, Inputs, Small Badges | `12dp` | `1dp` border on inputs/outlined buttons |
| Cards, List Tiles, FAB | `16dp` | `elevation: 0`, `1dp` `outlineVariant` border |
| Hero Daily Safe-to-Spend Card | `20dp` | Subtle primary-tinted shadow (`alpha: 0.18`, blur `16`) |
| Modal Bottom Sheets & Dialogs | `24dp` | Top corners only on sheets; `surfaceTintColor: Colors.transparent` |
| Status Pills, Progress Bars, Chips | `999dp` | Full pill |

---

## 5. Iconography & Motion

- **Single Unified Icon Set:** Material Icons (`Icons.*_outlined` for inactive/default states, filled `Icons.*` for active/selected navigation states). **Never use emojis as UI icons.**
- **Mascot:** `PouchyAvatar` appears on Splash, AppBar brand mark, Hero card, and Settings privacy card.
- **Haptics & Motion:**
  - Trigger `HapticFeedback.lightImpact()` on 1-tap presets and chip selections; `HapticFeedback.mediumImpact()` on saves, check-ins, and backup actions.
  - Keep micro-transitions between `150ms`–`250ms` with `Curves.easeOutCubic`.
  - Respect `MediaQuery.disableAnimationsOf(context)` — skip non-essential entrance animations when reduced motion is enabled.

---

## 6. Flutter Implementation Standards (from `ui-ux-pro-max` `--stack flutter`)

- **Theme Access:** Always read colors and typography via `Theme.of(context).colorScheme`, `Theme.of(context).textTheme`, and `Theme.of(context).extension<PouchySemanticColors>()!`. Never scatter raw `Color(0xFF...)` or `TextStyle(fontSize: ...)` in feature screens.
- **Lists & Performance:** Use `ListView.builder` / `SliverList` with stable `ValueKey(item.id)` for transaction and history lists; wrap animated hero/mascot widgets in `RepaintBoundary` where needed.
- **Accessibility:** Provide `Semantics` labels and `tooltip`s on all icon-only buttons, privacy toggles, and progress bars. Test regularly with TalkBack (Android) and VoiceOver (iOS).
- **Navigation:** Use declarative `GoRouter` with named/typed routes and `StatefulShellRoute.indexedStack` (max 4 bottom nav destinations).
