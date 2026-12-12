# AGENTS.md — AI Coding Agent & Contributor Guide

This file provides repository-specific instructions for AI coding agents (e.g., Codex, Claude Code, Gemini CLI, GitHub Copilot) and automated tooling working on **VibeQuickPDF**.

---

## 1. Repository Context & Status

- **Project:** VibeQuickPDF (`com.jittiponpannak.quick_vibe_pdf`)
- **Stack:** Flutter (Dart) + Native Android (Kotlin)
- **Final Release Before Archiving:** `v1.5.0` (updated from `v1.4.0`)
- **Primary Documentation Language:** English (`README.md`); Secondary: Thai (`README.th.md`)
- **Maintainer Intent:** This repository is finalized for archival at `v1.5.0`. Unless explicitly instructed by the user to start a fork or maintenance branch, prefer minimal, surgical edits (documentation, bug fixes, test stabilization) over large architectural rewrites.

---

## 2. Quick Orientation Map

Read these files first when orienting yourself to a task:

1. `pubspec.yaml` — Exact Dart/Flutter SDK constraints, dependencies, and app version (`1.5.0`).
2. `ARCHITECTURES.md` and `docs/ARCHITECTURE.md` — Layering and Dual-UI (Modern/Legacy) design.
3. `docs/ANDROID_STORAGE.md` — Native storage bridge details before touching `MainActivity.kt` or `file_service.dart`.
4. `lib/main.dart` — App entry point, theme wiring, and localization setup.
5. `analysis_options.yaml` — Lint rules enforced by `flutter analyze`.

### Key Code Locations

- **Screens:** `lib/screens/{home_screen,conversion_screen,licenses_screen}.dart`
- **Modern UI Views:** `lib/widgets/home/modern_home_view.dart`, `lib/widgets/conversion/modern_conversion_view.dart`
- **Legacy UI Views:** `lib/widgets/home/legacy_home_view.dart`, `lib/widgets/conversion/legacy_conversion_view.dart`
- **Shared Widgets:** `lib/widgets/shared_media_dialog.dart`, `lib/widgets/theme_toggle_button.dart`
- **Services:** `lib/services/{file_service,archive_service,pdf_service}.dart`
- **Models:** `lib/models/pdf_file.dart`
- **Localization:** `lib/l10n/app_localizations.dart`
- **Theme:** `lib/theme/app_theme.dart`
- **Android Native Bridge:** `android/app/src/main/kotlin/com/jittiponpannak/quick_vibe_pdf/MainActivity.kt`

---

## 3. Standard Commands

Always run static analysis and tests after making code changes:

```bash
# Install dependencies
flutter pub get

# Static analysis (must pass with zero new lint errors)
flutter analyze

# Full test suite
flutter test

# Targeted test execution
flutter test test/modern_ui_test.dart
flutter test test/legacy_ui_toggle_test.dart
flutter test test/simple_mode_test.dart
```

---

## 4. Non-Negotiable Invariants

When editing code, enforce every invariant below:

1. **Preserve Modern & Legacy UI Parity**
   - `HomeScreen` and `ConversionScreen` support toggling between Modern and Legacy views.
   - Do not add a callback, parameter, or user action to `modern_*_view.dart` without checking whether `legacy_*_view.dart` and `test/legacy_ui_toggle_test.dart` need corresponding updates.

2. **Preserve Simple Mode Behavior**
   - Changes to home controls or navigation must not break Simple Mode (`test/simple_mode_test.dart`).

3. **Keep Localization Complete (English + Thai)**
   - Never hardcode user-visible strings inside screens or widgets.
   - Add or update both English and Thai entries in `lib/l10n/app_localizations.dart`.

4. **Do Not Break the Android Storage / Intent Contract**
   - `lib/services/file_service.dart` and `android/app/src/main/kotlin/com/jittiponpannak/quick_vibe_pdf/MainActivity.kt` communicate over platform channels.
   - Any change to channel names, method names, argument keys, or returned payload shapes must be updated symmetrically on both sides and documented in `docs/ANDROID_STORAGE.md`.

5. **Safe Archive Extraction**
   - Any modification to `lib/services/archive_service.dart` must preserve path-traversal safeguards and pass both `test/archive_service_test.dart` and `test/archive_extract_test.dart`.

6. **Documentation Language & Version Consistency**
   - Keep `README.md` in **English** (default) and `README.th.md` in **Thai** (secondary).
   - Keep version references aligned at **`v1.5.0`** across `pubspec.yaml`, `CHANGELOG.md`, `README.md`, `README.th.md`, and architecture docs.

---

## 5. Change-to-Test Matrix

Run the corresponding test files whenever you touch a module:

| Modified Area | Required Tests |
| --- | --- |
| `lib/services/archive_service.dart` | `test/archive_service_test.dart`, `test/archive_extract_test.dart` |
| `lib/services/file_service.dart`, `lib/models/pdf_file.dart` | `test/file_registry_test.dart`, `test/widget_test.dart` |
| `lib/widgets/home/modern_home_view.dart`, `lib/widgets/conversion/modern_conversion_view.dart` | `test/modern_ui_test.dart`, `test/preview_test.dart` |
| `lib/widgets/home/legacy_home_view.dart`, `lib/widgets/conversion/legacy_conversion_view.dart` | `test/legacy_ui_toggle_test.dart` |
| Simple Mode logic in `home_screen.dart` | `test/simple_mode_test.dart` |
| `lib/screens/licenses_screen.dart` | `test/licenses_screen_test.dart` |
| `lib/l10n/app_localizations.dart`, `lib/theme/app_theme.dart` | Full `flutter test` |

---

## 6. Agent Workflow Checklist

Before concluding any task:
- [ ] Re-read modified files to verify no accidental edits to unrelated platform runners (`ios/`, `macos/`, `linux/`, `windows/`, `web/`).
- [ ] Verify `flutter analyze` passes cleanly.
- [ ] Verify `flutter test` passes cleanly (or explicitly report any environment blocker).
- [ ] Update `README.md` and `README.th.md` together if user-facing behavior or documentation links changed.
- [ ] Keep `CHANGELOG.md` synchronized if preparing or amending release notes.