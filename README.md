<p align="center">
  <img src="assets/icon.png" alt="VibeQuickPDF Icon" width="96" />
</p>

<h1 align="center">VibeQuickPDF</h1>

<p align="center">
  <strong>A fast, simple Android app that turns images into a PDF, with direct sharing from other apps supported.</strong>
</p>

<p align="center">
  <strong>English</strong> | <a href="README.th.md">ภาษาไทย</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/release-v1.5.0%20(Final)-blue" alt="Final Release v1.5.0" />
  <img src="https://img.shields.io/badge/status-archived-lightgrey" alt="Archived" />
  <img src="https://img.shields.io/badge/framework-Flutter-02569B?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/license-MIT-green" alt="License" />
</p>

> [!IMPORTANT]
> **Repository Archived — Final Release: `v1.5.0`**
>
> `v1.5.0` is the final planned release of VibeQuickPDF prior to archiving (updated from `v1.4.0`). No further feature development is planned, though the codebase remains open for reference, forks, and local builds.

---

## Overview

**VibeQuickPDF** (`com.jittiponpannak.quick_vibe_pdf`) is a Flutter application focused on quickly turning images into PDF files, alongside file previewing, archive extraction, and Android share-intent workflows. It supports both a **Modern UI** and a **Legacy UI** toggle, a streamlined **Simple Mode**, built-in light/dark theming, and bilingual localization (English and Thai).

### Key Features

- **Modern & Legacy UI Modes:** Switch seamlessly between the Modern interface (`modern_home_view`, `modern_conversion_view`) and the Legacy layout (`legacy_home_view`, `legacy_conversion_view`).
- **Simple Mode:** Streamlined home workflow for rapid, low-friction conversion tasks.
- **File & Archive Handling:** Built-in file registry, preview support, and archive extraction (`ArchiveService` and `FileService`).
- **Shared Media Intake:** Receive shared media directly from other apps via `SharedMediaDialog` and native Android intent handling.
- **Android Native Storage Bridge:** Deep Android storage integration handled in `MainActivity.kt` (see [Android Storage Guide](docs/ANDROID_STORAGE.md)).
- **Bilingual Support (EN / TH):** Full application localization via `lib/l10n/app_localizations.dart`.
- **Theme & Transparency:** Instant light/dark theme toggle (`ThemeToggleButton`) and an in-app Open Source Licenses viewer (`LicensesScreen`).

---

## Screenshots

| Default Home | Simple Mode | Conversion View |
| :---: | :---: | :---: |
| ![Default Home](assets/examples/home_default.png) | ![Simple Mode](assets/examples/home_simple.png) | ![Conversion View](assets/examples/convert.png) |

---

## Documentation

| Document | Purpose |
| --- | --- |
| [README.md](README.md) | Primary project documentation (English) |
| [README.th.md](README.th.md) | Secondary project documentation (ภาษาไทย) |
| [ARCHITECTURES.md](ARCHITECTURES.md) | High-level system architecture, UI parity, and platform boundaries |
| [AGENTS.md](AGENTS.md) | Operational guide for AI coding agents and automated contributors |
| [CHANGELOG.md](CHANGELOG.md) | Full release history through `v1.5.0` |
| [docs/USER_GUIDE.md](docs/USER_GUIDE.md) | End-user workflows and usage instructions |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Detailed internal architecture notes |
| [docs/ANDROID_STORAGE.md](docs/ANDROID_STORAGE.md) | Android scoped storage, permissions, and native file bridge details |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | Local development setup and build guidance |

---

## Getting Started

### Prerequisites

- Flutter SDK (see `pubspec.yaml` for the pinned SDK constraint)
- Dart SDK (bundled with Flutter)
- Android Studio / Android SDK for Android builds (primary target)
- Platform toolchains for Windows, macOS, Linux, iOS, or Web if building desktop/web targets

### Installation & Local Run

```bash
# 1. Clone the repository
git clone [https://github.com/jittiponpannak/vibequickpdf.git](https://github.com/jittiponpannak/vibequickpdf.git)
cd vibequickpdf

# 2. Install Flutter packages
flutter pub get

# 3. Run the application
flutter run
```

### Building

On Windows, you can use the included helper script:

```bat
build.bat
```

Or build directly with Flutter:

```bash
flutter build apk --release
```

---

## Running Tests

The repository includes unit and widget tests covering archive extraction, file registry, previews, Simple Mode, Modern/Legacy UI toggles, and the Licenses screen:

```bash
flutter analyze
flutter test
```

---

## Project Structure

```text
vibequickpdf/
├── android/               # Android native runner & MainActivity.kt storage/intent bridge
├── assets/                # App icons and README example screenshots
├── docs/                  # User guide, Android storage, architecture, and dev docs
├── ios/ linux/ macos/     # Multi-platform Flutter runner scaffolding
├── windows/ web/          # Desktop (Windows) and Web runner scaffolding
├── lib/
│   ├── l10n/              # English & Thai localizations
│   ├── models/            # Data models (pdf_file.dart)
│   ├── screens/           # Home, Conversion, and Licenses screens
│   ├── services/          # PDF, File, and Archive services
│   ├── theme/             # Light/dark theme configuration
│   └── widgets/           # Modern/Legacy views, shared media dialog, theme toggle
├── test/                  # Unit & widget test suite (9 test files)
├── ARCHITECTURES.md       # System architecture reference
├── AGENTS.md              # AI agent & contributor instructions
├── CHANGELOG.md           # Release history (final release: v1.5.0)
├── README.md              # English README (default)
└── README.th.md           # Thai README (secondary)
```

---

## Release Status (`v1.5.0`)

- **Final Release Version:** `v1.5.0` *(updated from `v1.4.0` prior to repository archiving)*
- **Highlights:** See [CHANGELOG.md](CHANGELOG.md) for the complete list of changes included in `v1.5.0`.

---

## Vibe-Coding with Human Reviews

| Version | Model Used |
| :---: | :---: |
| v1.0.0 – v1.2.2 | Gemini 3.1 Pro |
| v1.3.0 – v1.3.2 | Gemini 3.8 Flash |
| v1.4.0 – v1.5.0 | Gemini 4 Hydrogen |

---

## License

This project is licensed under the terms specified in the [LICENSE](LICENSE) file.