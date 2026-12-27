## Summary
<!-- Briefly describe what this PR changes and why. -->

## Related Milestone / Sprint
<!-- e.g., Sprint 1 — Encrypted DB PoC, PRD H-01 -->

## Type of Change
- [ ] `feat` — New feature
- [ ] `fix` — Bug fix
- [ ] `refactor` — Code restructuring (no behavior change)
- [ ] `test` — Adding or updating tests
- [ ] `chore` / `ci` / `docs` — Tooling, CI, or documentation

## Quality & Invariants Checklist
- [ ] All code, comments, and identifiers are in English (UI strings in `.arb` files)
- [ ] `dart format --output=none --set-exit-if-changed .` passes
- [ ] `flutter analyze` passes with zero warnings
- [ ] `flutter test` passes (including unit tests for any new domain logic)
- [ ] Financial invariants respected (`int64` money, local `YYYY-MM-DD` billing dates, atomic DB writes)
- [ ] Privacy respected (no sensitive financial data logged; respects Privacy Mode)
