# CV Studio — ATS-Friendly Resume & Cover Letter Builder

A cross-platform Flutter app (Android, Web, Desktop) for building clean, ATS-friendly resumes and matching cover letters — **100% local-first** with zero login required.

## Features

- **15 ATS-Safe Templates** with instant 1-click switching (zero data loss):
  Classic Single, Harvard Academic, Modern Minimal, Tech / SWE, Executive, Compact 1-Page, Clean Two-Column (Right & Left Sidebar), Nordic Clean, Corporate Split Header, Entry-Level / Fresher, Consultant / MBB, Editorial Accent, Healthcare / Clinical, and Slate Timeline.
- **12 Structured Sections + Custom Sections**:
  Personal Info & Links, Summary, Work Experience, Education, Skills (grouped), Projects, Certifications, Awards, Languages, Publications, Volunteer, and unlimited Custom Sections. Drag-and-drop section & entry reordering, show/hide toggles, and custom section headings.
- **Design Studio Controls**:
  Font family (Sans / Serif / Mono — offline standard PDF fonts for guaranteed ATS text extraction), font size, line height, margins, section spacing, accent color swatches + custom hex, date format switcher, A4 / US Letter, and 1-page compact preset.
- **Live Preview & Exports**:
  - True vector, text-selectable **PDF export & print** (`pdf` + `printing`)
  - Offline pure-Dart **DOCX (Word) export** (`archive` OOXML builder)
  - **JSON backup & import** (restore full workspace or single resume)
  - **Plain-text / ATS-parse preview** (exact reading order an ATS sees, copyable/exportable)
- **Built-in ATS Health Checker & JD Keyword Matcher**:
  Rule-based audit (contact completeness, standard headings, action verbs, quantified metrics, length, keyword balance) + paste a Job Description to see matched/missing keywords and match %.
- **Matching Cover Letter Builder**:
  Synced automatically with your active resume's header, accent color, typography, and paper size — exports to PDF, DOCX, and plain text.
- **BYO-Key AI Writer (Optional)**:
  Works locally with your own **Gemini API key** (default) or any **OpenAI-compatible endpoint** to rewrite bullets with impact/metrics, draft professional summaries, tailor for a job description, or generate cover letters. Keys stay on your device only.
- **Adaptive Material 3 UI**:
  Light & Dark mode, bottom navigation on phone, NavigationRail + live split-screen Editor/Preview on tablet, desktop, and web.

## Getting Started

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

> If you want to generate desktop runner folders (`linux/`, `macos/`, `windows/`) or regenerate Gradle wrappers for your local SDK version, run:
> ```bash
> flutter create .
> ```
> (This preserves `lib/`, `test/`, and `pubspec.yaml`.)

## Project Structure

```text
lib/
├── main.dart
├── domain/
│   ├── models/          # Immutable resume, cover letter, template, ATS & AI models
│   └── use_cases/       # Sample data, ATS analyzer, plain-text exporter, date formatter
├── data/
│   ├── services/        # Local storage, PDF, DOCX (OOXML), AI client, export/import
│   └── repositories/    # StudioRepository single source of truth
└── ui/
    ├── core/            # Material 3 theme & shared widgets
    └── features/        # studio, editor, templates, preview, ats, cover_letter, settings
```

## Privacy

- Zero tracking, zero accounts, zero cloud database.
- All resumes, cover letters, and optional API keys are stored locally using `shared_preferences`.
- API requests are made only when you tap an AI action button and go directly from your device to your configured AI provider.

## Release Builds (GitHub Actions — APK + Windows EXE)

- Every push to `main` builds the Android APKs and the Windows build; the run's artifacts are downloadable from the **Actions** tab.
- Push a tag matching the pubspec version (e.g. `v1.0.0`) to attach the builds to a GitHub Release: `CVStudio-v1.0.0.apk` (universal), `CVStudio-arm64-v1.0.0.apk`, `CVStudio-armv7-v1.0.0.apk`, and `CVStudio-Windows-x64-v1.0.0.zip` (contains `cv_studio.exe` — extract the zip and run the exe from the extracted folder).
- This repo intentionally does not commit the `windows/` runner or the Gradle wrapper. CI generates them from throwaway Flutter projects (3.24.5 for the Android Gradle wrapper, matching the committed `android/` scaffold; latest stable for the Windows runner, whose template targets current Visual Studio versions) and copies only the wrapper / `windows/` folder in — `lib/`, `test/`, `pubspec.yaml`, and the `com.cvstudio.app` application id are untouched.
- Release APKs use the committed `keystore/release.jks` (hobby signing key, same key as the author's other apps) so updates install cleanly over previous versions. For a production release, move the keystore passwords to GitHub Secrets and sign from there.
