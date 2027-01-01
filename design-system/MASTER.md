# Pouchy Master Design System — Warm Organic Paper-Craft

> **Stack:** Flutter (Material 3, adaptive Android & iOS)  
> **Style Direction:** Warm Organic Paper-Craft (Calm, Tactile, Human-First Finance)  
> **Core Principle:** **"Speed & Calm"** — Warm paper textures, organic curved surfaces, zero harsh 1px gray borders, and effortless 3–5 second money logging.

---

## 1. Color System & Semantic Tokens

### 1.1 Light Mode (`Brightness.light` — Cream Paper)
| Semantic Token | Hex | Flutter Mapping | Contrast / Usage |
|---|---|---|---|
| `surface` (Cream Paper) | `#FAF3E6` | `colorScheme.surface` | Primary warm paper scaffold canvas |
| `creamPaperDeep` | `#F6EAD4` | Hero / Organic Split | Deeper cream accent for hero & onboarding |
| `surfaceContainerLowest` | `#FFFDF8` | `colorScheme.surfaceContainerLowest` | Tonal cards (no harsh 1px gray border, soft warm shadow) |
| `surfaceContainerLow` | `#F3E7D1` | `colorScheme.surfaceContainerLow` | Recessed tonal surfaces, pill tracks, inputs |
| `surfaceContainerHigh` | `#EADBC2` | `colorScheme.surfaceContainerHigh` | Progress tracks & pressed fills |
| `primary` (Deep Leaf Green) | `#28743E` | `colorScheme.primary` | 5.7:1 on `#FFFDF8` — Primary CTA & active pills |
| `onPrimary` | `#FFFDF8` | `colorScheme.onPrimary` | High-contrast warm white on Deep Leaf |
| `secondary` (Olive Leaf) | `#479442` | `colorScheme.secondary` | Center circular `+` FAB & positive highlights |
| `primaryContainer` (Mint Sage) | `#A4D8C1` | `colorScheme.primaryContainer` | Organic accent panel (Onboarding, Income, Needs) |
| `onPrimaryContainer` | `#173B2C` | `colorScheme.onPrimaryContainer` | 9.8:1 on `#A4D8C1` |
| `tertiary` (Warm Apricot) | `#F0C387` | `colorScheme.tertiary` | Savings Jars card, Expense curved panel, Wants |
| `onTertiary` | `#254043` | `colorScheme.onTertiary` | 7.6:1 on `#F0C387` |
| `onSurface` (Dark Ink) | `#254043` | `colorScheme.onSurface` | 11.4:1 on `#FFFDF8` — Primary ink |
| `onSurfaceVariant` (Muted Ink) | `#536B6E` | `colorScheme.onSurfaceVariant` | 5.3:1 on `#FFFDF8` — Subtitles & captions |
| `error` (Warm Terracotta) | `#C2413B` | `colorScheme.error` | 5.4:1 on `#FFFDF8` — Overspend & destructive actions |

### 1.2 Dark Mode (`Brightness.dark` — Deep Forest)
| Semantic Token | Hex | Flutter Mapping | Contrast / Usage |
|---|---|---|---|
| `surface` (Deep Forest) | `#103231` | `colorScheme.surface` | Primary deep forest canvas |
| `surfaceContainerLowest` | `#184240` | `colorScheme.surfaceContainerLowest` | Elevated forest tonal cards |
| `surfaceContainerLow` | `#143A39` | `colorScheme.surfaceContainerLow` | Recessed surfaces & pill tracks |
| `surfaceContainerHigh` | `#21514F` | `colorScheme.surfaceContainerHigh` | Progress tracks & active wells |
| `primary` (Soft Mint Leaf) | `#7FD4A8` | `colorScheme.primary` | 8.1:1 on `#103231` — Primary CTA & highlights |
| `onPrimary` | `#0E2C22` | `colorScheme.onPrimary` | Deep ink on Mint Leaf |
| `secondary` (Soft Olive) | `#65B867` | `colorScheme.secondary` | Center circular `+` FAB |
| `primaryContainer` (Forest Sage) | `#1F4F48` | `colorScheme.primaryContainer` | Soft dark Mint panel |
| `onPrimaryContainer` | `#D7F5E7` | `colorScheme.onPrimaryContainer` | High-contrast mint ink |
| `tertiary` (Muted Apricot) | `#3D3326` | `colorScheme.tertiary` | Warm dark apricot jar/expense panel |
| `onTertiary` | `#F5D4A6` | `colorScheme.onTertiary` | Warm apricot ink (8.4:1) |
| `onSurface` (Warm Cream Ink) | `#F2ECE1` | `colorScheme.onSurface` | 12.2:1 on `#103231` |
| `onSurfaceVariant` (Sage Ink) | `#A8C2BE` | `colorScheme.onSurfaceVariant` | 7.2:1 on `#103231` |
| `error` (Warm Coral) | `#F08078` | `colorScheme.error` | 5.8:1 on `#103231` |

### 1.3 Financial Intent & Sheet Morph Panels (`PouchySemanticColors`)
- **Needs (Thiết yếu):** Deep Leaf `#28743E` (Light) / `#7FD4A8` (Dark)
- **Wants (Mong muốn):** Warm Apricot Ink `#A65E18` (Light) / `#F0C387` (Dark)
- **Savings / Jars (Tiết kiệm):** Mint Sage Deep `#1D6F5A` (Light) / `#8BE0C5` (Dark)
- **Quick Add Curved Morph Panel:**
  - Expense -> Warm Apricot (`#F0C387` Light / `#3B3124` Dark)
  - Income -> Mint Sage (`#A4D8C1` Light / `#1D4B43` Dark)
  - Transfer -> Soft Slate Paper (`#D6E2E0` Light / `#223F44` Dark)

---

## 2. Typography (`Cabin` + `Open Sans`)

- **Display / Headings / Money (`Cabin`):** Friendly humanist geometric sans with full Vietnamese diacritics support. All VND figures **MUST** include `FontFeature.tabularFigures()`.
- **Body / Labels / Captions (`Open Sans`):** Crisp, legible body font with line-height `1.4`–`1.5` to prevent stacked Vietnamese diacritic clipping (`ế`, `ộ`, `ử`, `ẵ`).

---

## 3. Surfaces, Concentric Radii & Paper Texture

- **No harsh 1px gray borders** on standard cards. Use tonal separation (`#FFFDF8` on `#FAF3E6`, or `#184240` on `#103231`) paired with ultra-soft warm ambient shadow (`alpha: 0.05`, `blurRadius: 16`, `offset: (0, 6)` in Light Mode).
- **Large Organic Radii:**
  - Tonal Cards: `24dp` (concentric inner badge with `12dp` padding = `12dp` inner radius)
  - Hero / Apricot / Mint Panels: `28dp`
  - Asymmetric Sheet Morph Panel: `topRight: 36dp, topLeft: 20dp`
  - Pills, CTAs, Switchers, Progress Bars: `999dp` (full pill)
- **Paper Grain Overlay:** Deterministic `CustomPaint` micro-grain at `~0.025` opacity in Light Mode wrapped in `IgnorePointer` (zero hit-test interference, zero FPS impact).

---

## 4. Navigation & Motion Craft

- **Custom Organic Bottom Bar:** Warm cream/white bar with thin outlined icons and a **centered circular `+` button (`#479442`)** nestled in a background-matched cutout ring (`Home · Wallets · [+] · Reports · Settings`), respecting `SafeArea`. No floating square FAB overlapping scroll content.
- **Motion Principles (always honoring `MediaQuery.disableAnimationsOf(context)`):**
  - **Rolling Digits (`PouchyRollingAmount`):** Smooth `260ms` `easeOutCubic` numeric interpolation on hero balances.
  - **Morphing Panels (`AnimatedContainer` `250ms` `easeOutCubic`):** Smooth color/surface morph when switching Expense / Income / Transfer.
  - **Tactile Press (`PouchyPressable` + `HapticFeedback.lightImpact()`):** Spring-like scale (`0.96–0.98`, `140ms`) on Habit `+` buttons, center `+` bar button, and primary pills.
  - **Staggered Reveal (`PouchyStaggeredReveal`):** Gentle `45ms` stagger, `12dp` upward slide + fade on screen load.
  - **Mascot Breathing (`PouchyAvatar(breathe: true)`):** Subtle `±3dp` float on Onboarding & Empty States.
