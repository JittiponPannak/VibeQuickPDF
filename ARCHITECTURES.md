# VibeQuickPDF Architecture

> **Release Baseline:** `v1.5.0` (Final Release before Archiving)  
> **Application ID:** `com.jittiponpannak.quick_vibe_pdf`  
> **Related Docs:** [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) · [docs/ANDROID_STORAGE.md](docs/ANDROID_STORAGE.md) · [AGENTS.md](AGENTS.md)

---

## 1. Architectural Overview

VibeQuickPDF follows a **layered Flutter client architecture** with a heavy **Android native platform bridge** in Kotlin. Business logic is isolated in stateless/stateful Dart service classes (`lib/services/`), while screens (`lib/screens/`) coordinate state and delegate rendering to interchangeable **Modern** and **Legacy** presentation views (`lib/widgets/`).

### Layer Breakdown

| Layer | Directory / Entry Point | Responsibility |
| --- | --- | --- |
| **App Bootstrap** | `lib/main.dart` | Initializes Flutter bindings, theme mode, locale configuration, and root navigation. |
| **Theme & Localization** | `lib/theme/app_theme.dart`, `lib/l10n/app_localizations.dart` | Centralized Material light/dark styling and English/Thai string catalogs. |
| **Screen Controllers** | `lib/screens/` | Owns screen-level state, service orchestration, navigation, and mode switching (Modern vs. Legacy, Simple Mode). |
| **Presentation Views** | `lib/widgets/` | Stateless/UI-focused views separated by UI generation (`home/`, `conversion/`) plus shared dialogs and controls. |
| **Domain Models** | `lib/models/pdf_file.dart` | Strongly typed representation of managed PDF/input documents and file metadata. |
| **Core Services** | `lib/services/` | File registry & storage I/O (`file_service.dart`), archive extraction (`archive_service.dart`), and PDF operations (`pdf_service.dart`). |
| **Native Platform Layer** | `android/.../MainActivity.kt` | Platform channels, Android Scoped Storage / SAF handling, and incoming share-intent bridging. |

---

## 2. Module Responsibilities

### 2.1 Screens (`lib/screens/`)

- **`home_screen.dart`**: Primary landing controller. Coordinates file selection, file registry updates, Simple Mode state, Modern/Legacy UI switching, incoming shared media handoff (`SharedMediaDialog`), and navigation to conversion or licenses.
- **`conversion_screen.dart`**: Orchestrates conversion workflows, file previews, output actions, and delegates UI layout to either `modern_conversion_view.dart` or `legacy_conversion_view.dart`.
- **`licenses_screen.dart`**: Renders bundled open-source package attributions independently from Flutter's default license page.

### 2.2 Dual-UI View Architecture (`lib/widgets/`)

A defining architectural pattern in VibeQuickPDF is **explicit separation of UI eras** so users can toggle between layouts without duplicating service logic:

| Feature Area | Modern View | Legacy View | Shared Controller |
| --- | --- | --- | --- |
| **Home** | `lib/widgets/home/modern_home_view.dart` | `lib/widgets/home/legacy_home_view.dart` | `lib/screens/home_screen.dart` |
| **Conversion** | `lib/widgets/conversion/modern_conversion_view.dart` | `lib/widgets/conversion/legacy_conversion_view.dart` | `lib/screens/conversion_screen.dart` |

Shared reusable UI components:
- **`shared_media_dialog.dart`**: Modal flow for inspecting and routing files shared into VibeQuickPDF from external apps.
- **`theme_toggle_button.dart`**: Reusable light/dark mode switch control.

### 2.3 Services (`lib/services/`)

- **`file_service.dart`**: Largest Dart service layer module; manages file discovery, file registry tracking, path/URI resolution, persistence, and interaction with Android storage channels.
- **`archive_service.dart`**: Handles reading and extracting compressed archive files before conversion or preview.
- **`pdf_service.dart`**: Thin service facade coordinating PDF generation/processing operations.

### 2.4 Data Models (`lib/models/`)

- **`pdf_file.dart`**: Core immutable/structured model representing document entries passed between `FileService`, `HomeScreen`, and `ConversionScreen`.

---

## 3. Native Android Integration

Android is the primary production target with substantial native logic inside:
- `android/app/src/main/kotlin/com/jittiponpannak/quick_vibe_pdf/MainActivity.kt`
- `android/app/src/main/AndroidManifest.xml`

Key responsibilities of the Android native layer:
1. **Intent & Share Handling:** Captures `ACTION_SEND` / `ACTION_SEND_MULTIPLE` (or file-open intents) declared in `AndroidManifest.xml` and forwards payload URIs to Flutter for display in `SharedMediaDialog`.
2. **Scoped Storage & File Access:** Bridges Android `content://` URIs, MediaStore/SAF permissions, and safe file reads/writes across modern Android API levels. Refer to `docs/ANDROID_STORAGE.md` for exact channel method names and permission flows.
3. **Platform Lifecycle:** Coordinates activity results and Flutter engine channel registration.

*(Other platform folders—`ios/`, `macos/`, `linux/`, `windows/`, `web/`—retain standard Flutter runner scaffolding for cross-platform compilation.)*

---

## 4. Key Data Flows

### 4.1 Standard Conversion Flow
1. User selects files or toggles Simple Mode in `HomeScreen` (`modern_home_view` or `legacy_home_view`).
2. `FileService` registers and validates inputs (invoking `ArchiveService` when compressed archives are supplied).
3. `HomeScreen` navigates to `ConversionScreen` with the prepared file models (`PdfFile`).
4. `ConversionScreen` renders previews and triggers `PdfService` + `FileService` to generate and save the resulting PDF via Dart I/O or Android native storage bridges.

### 4.2 External Share-Intent Flow (Android)
1. External app sends media/files to `MainActivity.kt`.
2. `MainActivity.kt` resolves URI access and delivers file metadata over the platform channel to Flutter.
3. `HomeScreen` presents `SharedMediaDialog` so the user can confirm, filter, or route shared items directly into conversion.

---

## 5. Verification & Test Architecture

Every architectural boundary maps to dedicated tests in `test/`:

| Architectural Area | Test File(s) |
| --- | --- |
| App bootstrapping & core flows | `test/widget_test.dart` |
| Modern UI layout & interactions | `test/modern_ui_test.dart` |
| Legacy UI toggle & parity | `test/legacy_ui_toggle_test.dart` |
| Simple Mode behavior | `test/simple_mode_test.dart` |
| File registry & state | `test/file_registry_test.dart` |
| Archive parsing & extraction | `test/archive_service_test.dart`, `test/archive_extract_test.dart` |
| Document preview behavior | `test/preview_test.dart` |
| Licenses screen | `test/licenses_screen_test.dart` |

---

## 6. Design Constraints & Archival Notes

- **Parity Rule:** Any functional change to Home or Conversion flows must remain compatible with both `modern_*` and `legacy_*` views.
- **Localization Rule:** All user-facing strings must exist in both English and Thai inside `lib/l10n/app_localizations.dart`.
- **Archived Status (`v1.5.0`):** Treat `v1.5.0` as the frozen reference architecture. Future forks should audit Android target SDK and Flutter plugin compatibility in `pubspec.yaml` and `android/app/build.gradle.kts` before upgrading dependencies.