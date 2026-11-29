# Changelog

All notable changes to **VibeQuickPDF** are documented in this file.  
`v1.4.0` is the final major release, and the repository is archived.

---

## [1.4.0] — 2026-11-29

### Added

- **Modern "Express Family-Friendly" UI/UX Overhaul**: Redesigned the Home and Conversion screens (`ModernHomeView`, `ModernConversionView`) with high-contrast semantic color tokens (`AppPalette` in `lib/theme/app_theme.dart`), 1-tap Camera/Gallery/Create PDF/Import PDF action cards on Home, pill-based `PDF`/`ZIP` and `Combined`/`Separate` selectors, 2-column photo cards with direct previous/next/delete controls, and a clearer output summary with a Save/Share dock.
- **Legacy UI Toggle**: Added a **Legacy UI** checkbox option in the Home screen `...` overflow menu, persisted to `vibe_settings.json` (`appLegacyUiNotifier`), allowing users to switch back to the classic `LegacyHomeView` and `LegacyConversionView` layouts at any time.
- **Simple Mode**: Added a toggleable **Simple Mode** option in the Home screen `...` overflow menu, persisted to `vibe_settings.json` across app launches.
- **Direct Image-to-PDF Conversion**: In Simple Mode, tapping **Select Images to PDF** on the Home screen opens the image picker directly and converts selected images into a saved PDF without intermediate editor or export options.
- **Simplified Incoming Share Flow**: When receiving shared images in Simple Mode, the shared media bottom sheet offers only **Quick PDF & Share** (convert and share immediately) and **Convert to PDF & Save** (convert and save to device storage).
- **GitHub Link in Overflow Menu**: Added a **GitHub** item in the Home screen `...` overflow menu (`url_launcher`, plus Android `<queries>` HTTPS intent visibility in `AndroidManifest.xml`) linking directly to the project repository.
- **Open-Source Licenses Screen**: Added `LicensesScreen` (`lib/screens/licenses_screen.dart`), accessible from **Licenses** in the Home screen overflow menu, displaying the app's MIT license alongside third-party dependencies with live search and an **All** / **Direct** dependency filter.
- **New Test Suites**: Added `test/simple_mode_test.dart`, `test/modern_ui_test.dart`, `test/legacy_ui_toggle_test.dart`, and `test/licenses_screen_test.dart`, and updated `test/widget_test.dart` for both modern and legacy flows.

### Changed

- Hidden advanced options (such as *Import PDF From File*) from the Home screen overflow menu while Simple Mode is enabled.
- Updated `SharedMediaDialog` styling to align with the modern UI palette while preserving legacy styling when Legacy UI is enabled.
- Replaced README screenshots with updated `v1.4.0` UI screenshots (`home_default.png`, `home_simple.png`, `convert.png`).
- Updated `README.md`, `README.en.md`, and `CHANGELOG.md` for `v1.4.0` as the final major release before archiving, including `v1.4.0` (Gemini 4 Hydrogen) in the AI model usage table.

---

## [1.3.2] — 2026-11-10

### Added

- **Public Documents Storage**: Saved PDF and ZIP files on Android are now written to `Documents/VibeQuickPDF/` via `MediaStore` (Android 10+) or legacy external storage (Android ≤9) instead of app-private storage.
- **Private File Registry (`vibe_pdf_registry.json`)**: Home screen now displays files tracked in a private JSON registry rather than scanning directories, with automatic one-time migration from the legacy `VibePDFs/` folder.
- **Import PDF From File**: Added an Android Storage Access Framework (`ACTION_OPEN_DOCUMENT`) picker in the Home screen menu to register existing external PDFs into the app's list, marked with an *Imported* badge.
- **Safe Delete for Imported PDFs**: Deleting an imported file now offers a choice between *Remove from List* (unregister only) and *Delete File* (delete from device storage and unregister).
- **Duplicate Import Prevention**: Prevented importing PDFs that are already registered—even when picked via a different SAF/OEM URI—using MediaStore ID, canonical/relative path, and size + SHA-256 hash matching.
- **Registry Unit & Widget Tests**: Added `test/file_registry_test.dart`.

### Changed

- **Android Build Toolchain Upgrade**: Updated Android Gradle setup for Flutter `3.47.9` (Gradle `9.3.1`, AGP `9.1.0`, Kotlin `2.4.0`, Java 17) and removed the redundant explicit `kotlin-android` plugin declaration in `android/app/build.gradle.kts`.
- Updated AI model usage table in `README.md` (`v1.3.0 – v1.3.2` using Gemini 3.8 Flash).

---

## [1.3.1] — 2026-10-09

### Added

- **Quick PDF & Share (on Incoming Share)**: Reintroduced one-tap Quick PDF generation as a third option in the shared media bottom sheet, immediately converting received images to PDF and launching the system share sheet without opening the editor.
- Updated dependencies (`pubspec.yaml` / `pubspec.lock`).

---

## [1.3.0a] — 2026-10-04

### Added

- **Temporary PDF Preview**: Added a *Preview* button in the conversion screen that builds a temporary PDF, opens it via the system viewer, and automatically deletes the temporary file once the preview modal is dismissed or the screen closes (`test/preview_test.dart`).
- **Dark Mode**: Added Light, Dark, and System theme support across the app.
- **ZIP Export & Archive Extraction**:
  - Added an **Export Format** dropdown (`PDF` / `ZIP`) above the merge switch on the conversion screen, supporting both merged and split ZIP archives.
  - Added automatic image extraction when receiving archive files (`.zip`, `.tar`, `.tar.gz`, `.tgz`, `.gz`) via Android share intents (`ArchiveService`, `test/archive_service_test.dart`, `test/archive_extract_test.dart`).
- **Enhanced Page Reordering & Shared Media Flow**: Added drag-and-drop grid reordering, tap-to-reorder modal, and a unified shared media bottom sheet (Append / Create New).

### Changed

- Consolidated the Home screen AppBar actions (Refresh, Theme toggle, Language switcher) into a single overflow popup menu (`Icons.more_vert`) and centered the app title/version header.
- Removed the legacy in-screen Quick PDF toggle switch on the conversion screen.

---

## [1.2.2] — 2026-08-11

### Added

- Finalized camera capture buttons, launcher icons (`assets/icon.png`, `assets/icon.svg`, Android/iOS mipmaps), and MIT License (`LICENSE`).
- Changed Android package ID / namespace to `com.jittiponpannak.vibe_quick_pdf` (commit `91dd580` shortly after tag `1.2.2`).

---

## [1.2.1] — 2026-08-11

### Added

- Added a prompt for handling PDF creation when images are shared from external apps.
- Added camera photo capture options alongside gallery selection.
- Updated project metadata and dependencies.

---

## [1.1.0] — 2026-08-07

### Added

- **Quick Create & Export PDF**: Initial implementation of fast PDF creation and sharing.
- **Share Verification & Retry**: Upgraded to `SharePlus` and added a retry dialog when sharing does not report success.
- **Visible Version Display**: Displayed the app version number in the Home screen header (`package_info_plus`).
- Added initial screenshots and expanded `README.md`.

---

## [1.0.0] — 2026-07-20

### Added

- Initial release of **VibeQuickPDF**.
- Multi-image selection, merge/split PDF generation (`pdf` package), local file listing, opening, sharing, and deleting.
- Thai and English localization support.
