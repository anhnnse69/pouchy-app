---
name: pouchy-release-workflow
description: >-
  Standard phased Git, Pull Request, Semantic Versioning, and Android/iOS
  Release Packaging workflow for Pouchy App. Use when preparing commits,
  opening PRs, reviewing/merging releases, bumping pubspec.yaml + CHANGELOG.md,
  or cutting SemVer tags (vX.Y.Z) to trigger automated APK/AAB/IPA builds.
---

# Pouchy Release & Version Control Workflow

Run this workflow phase by phase. **Never** commit, merge, tag, or push without explicit user confirmation for that phase.

---

## Phase 1: Pre-Flight Verification (Local Quality Gate)

Before staging or committing, confirm the working tree passes the exact CI pipeline:

```powershell
flutter gen-l10n
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
dart run tool/check_coverage.dart
```

Checklist:
- [ ] Zero hardcoded user-facing strings in `lib/` (both `app_vi.arb` and `app_en.arb` updated).
- [ ] No sensitive files staged (`android/key.properties`, `*.jks`, `*.keystore`, `*.p12`, `*.db`, `*.pouchy`, `.env`).
- [ ] All mandatory domain/data/util/database files have `100.0%` coverage.

---

## Phase 2: Branching & Conventional Commits

Never commit directly to `develop` (or `main`). Use a scoped branch (`feat/<slug>`, `fix/<slug>`, `chore/<slug>`, `release/vX.Y.Z`):

```powershell
git checkout -b feat/<short-slug>
```

Group changes into clean, logical **Conventional Commits** (100% English):
- `feat(<scope>): ...` — new user-facing capability
- `fix(<scope>): ...` — bug or UI overflow/contrast fix
- `refactor(<scope>): ...` — structural cleanup without behavior change
- `test(<scope>): ...` — unit, widget, or E2E acceptance tests
- `ci(<scope>): ...` — GitHub Actions workflows or build signing setup
- `docs(<scope>): ...` — `PRODUCT.md`, `MASTER.md`, `CHANGELOG.md`, workspace rules/skills

Push the branch to `origin`:

```powershell
git push -u origin <branch-name>
```

---

## Phase 3: Pull Request & Human Review

1. Open a Pull Request targeting `develop` (primary integration & release branch) using `.github/PULL_REQUEST_TEMPLATE.md`.
2. Verify `.github/workflows/ci.yml` passes all checks on GitHub Actions.
3. **Stop and wait for explicit user approval** before merging or tagging.

---

## Phase 4: Merge (After User Approval)

Once the user approves the PR:
1. Squash-merge or merge the PR into `develop` on GitHub (or locally with `--no-ff` if instructed).
2. Sync local `develop`:

```powershell
git checkout develop
git pull origin develop
```

---

## Phase 5: Version Bump, Changelog & SemVer Tag

Only run this phase when the user explicitly asks to cut a release version (e.g., `v0.1.0`, `v0.2.0-rc.1`, `v1.0.0`):

1. Bump `pubspec.yaml` (`version: X.Y.Z+N`) using the repo helper:
   ```powershell
   dart run tool/bump_version.dart <X.Y.Z> <buildNumber>
   ```
2. Move items from `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD` in `CHANGELOG.md`.
3. Re-run `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, and `flutter test`.
4. Commit the release metadata and create an annotated SemVer tag:
   ```powershell
   git add pubspec.yaml CHANGELOG.md
   git commit -m "chore(release): v<X.Y.Z>"
   git tag -a v<X.Y.Z> -m "Release v<X.Y.Z>"
   git push origin develop --follow-tags
   ```

---

## Phase 6: Automated Packaging & Distribution Check

Pushing `v<X.Y.Z>` automatically triggers `.github/workflows/release.yml`:
1. **Verify:** Re-runs format, analyze, tests, and 100% coverage gate.
2. **Android (`ubuntu-latest`):** Builds `pouchy-v<X.Y.Z>-android.apk` (direct install) and `pouchy-v<X.Y.Z>-android.aab` (Google Play) using GitHub Secrets when configured.
3. **iOS (`macos-latest`):** Builds signed `pouchy-v<X.Y.Z>-ios.ipa` (TestFlight/App Store/Ad-Hoc when Apple secrets are configured) or `pouchy-v<X.Y.Z>-ios-unsigned.ipa` fallback.
4. **GitHub Release:** Publishes release notes, `SHA256SUMS.txt`, and all Android/iOS packages under GitHub Releases.

For dry-run builds without creating a tag, trigger **Release (Android & iOS)** manually via GitHub Actions `workflow_dispatch`.
