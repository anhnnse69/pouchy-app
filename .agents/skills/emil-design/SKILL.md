---
name: emil-design
description: "Emil Kowalski's complete UI Craft & Motion Engineering suite. Covers Design Engineering (when and how to animate, curves, durations, springs, reduced motion), Native Mobile UX & Feel (touch feedback, safe areas, dvh/svh, gesture surfaces), Animation Choreography & Staggering, Micro-interactions, Gestures, Apple-grade visual details, and UI Deconstruction. Use when building or polishing smooth animations, touch interactions, motion timing, transitions, or native mobile feel."
metadata:
  version: 1.0.0
---

# Emil Kowalski UI Craft & Motion Engineering

Taste is the differentiator. Every detail compounds into an interface people love without knowing why. This skill guides the design, animation, choreography, and native feel of UI elements using Emil Kowalski's core principles.

## Quick Reference & Modules

| Domain | Guidance & Principles | Module Reference |
|---|---|---|
| **Design Engineering** | Decision sequence (Gate: should it animate?), purpose naming, easing curves, timing, springs, reduced motion | `modules/emil-design-eng/SKILL.md` |
| **Mobile & Native Feel** | Tap highlight removal, `:active` states, `100dvh`/`100svh`, safe areas, touch actions, status bar colors | `modules/mobile-native/SKILL.md` |
| **Apple Design Standards** | Spatial hierarchy, glassmorphic surfaces, subtle borders, high-contrast typography, tactile feedback | `modules/apple-design/SKILL.md` |
| **Animation Choreography** | Staggered entries/exits, shared element layout morphing, sequence timing | `modules/choreograph/SKILL.md` |
| **Gestures & Touch** | Drag-to-dismiss, swiping momentum, spring velocity retention, interruption | `modules/gestures/SKILL.md` |
| **UI Deconstruction & Shift**| Deconstruct edge cases, prevent layout shift, empty states, error states | `modules/break-ui/SKILL.md` & `modules/fix-layout-shift/SKILL.md` |

---

## Core Principles

### 1. Gate: Should It Animate At All?
- **100+ times/day** (keyboard shortcuts, quick search, frequent taps): **No animation.** Instant state change.
- **Tens of times/day** (hover states, tab switches, list selections): Fast & subtle (100–160ms) or nothing.
- **Occasional** (modals, bottom sheets, toasts): Standard motion (150–250ms).
- **Rare / First-time** (onboarding, success celebration): High delight budget.

### 2. Easing & Duration Rules
- **Never use `ease-in` for UI entrances.** It delays the exact moment the user is watching.
- Use **`ease-out`** (`cubic-bezier(0.23, 1, 0.32, 1)`) for entrances (200–250ms).
- Use **`ease-in-out`** (`cubic-bezier(0.77, 0, 0.175, 1)`) for on-screen movement/morphing.
- **Duration caps:** Keep standard UI animations under **250ms** (modals/sheets max 300–400ms).
- **Never `scale(0)`:** Start from `scale(0.95)` + `opacity: 0`.

### 3. Native Mobile Feel
- **Disable sticky hover on touch:** Always gate `:hover` with `@media (hover: hover) and (pointer: fine)`.
- **Immediate press feedback:** Provide tactile `:active` scale (`scale(0.97)`) on touch/press (100–160ms).
- **Viewport height safety:** Use `100dvh` for dynamic app shells and `100svh` for hero sections.
- **Safe Area Insets:** Pad headers with `env(safe-area-inset-top)` and bottom bars with `env(safe-area-inset-bottom)`.

### 4. Choreography & Interruption
- **Stagger list entries:** 30–60ms delay between consecutive items (max total 300ms).
- **Interruptible motion:** Use spring physics or retargetable transitions so rapid taps don't cause sudden jumps.
- **Always support reduced motion:** Fall back gracefully to simple opacity fades.

---

## Self-Check Checklist

- [ ] Is high-frequency UI (100+/day) kept free of sluggish animations?
- [ ] Are durations under 250ms with a strong `ease-out` curve?
- [ ] Is scale animation starting at `0.95` instead of `0`?
- [ ] Are touch press states (`:active` / tap scale) immediate and clear?
- [ ] Is `@media (prefers-reduced-motion)` handled properly?
