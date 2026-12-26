# CV Studio — ATS Resume & Cover Letter Builder

Build a clean, professional resume that gets past Applicant Tracking Systems (ATS) — and a matching cover letter — right from your phone or computer.

CV Studio is free and private: no account, no login, and your documents never leave your device unless you export or share them yourself.

## Download

**Android**

Download the latest APK from the [Releases page](https://github.com/codegeasse1/cv-studio/releases), transfer it to your phone, and tap the file to install. On most phones you will need to allow installs from your browser or file manager the first time.

**Windows**

Download `CVStudio-Windows-x64-v1.0.0.zip` (or the latest version) from the [Releases page](https://github.com/codegeasse1/cv-studio/releases), extract it anywhere, and double-click `cv_studio.exe`. Because the app is not code-signed, Windows SmartScreen may show a warning — choose **More info → Run anyway**.

## What you can do

- **Create resumes with 15 ATS-safe templates** — from classic and executive styles to tech, healthcare, academic, and compact one-page designs. Switch templates with one tap; your content is never lost.
- **Edit 12 structured sections** — summary, experience, education, skills, projects, certifications, awards, languages, publications, volunteer work, plus your own custom sections. Reorder sections and entries by dragging, and hide any section you don't need.
- **Make it yours** — choose font style and size, line spacing, margins, accent color, A4 or US Letter paper, and date format. A one-page compact preset is built in.
- **See a live preview** — exactly how your resume will look on paper, updating as you type.
- **Check your ATS score** — a built-in checker reviews contact details, headings, action verbs, quantified achievements, and overall length, and tells you what to fix. You can also paste a job description to see which keywords you match and which are missing.
- **Write a matching cover letter** — automatically styled to look like your resume, with the same colors and fonts.
- **Export anywhere** — save your resume and cover letter as PDF (text-selectable, ready to upload to job portals), DOCX for Word, plain text, or a JSON backup you can import later on any device.

## Getting started

1. Add your details — the sample resume shows you how each section works.
2. Pick a template you like.
3. Run the ATS checker and fix anything it flags.
4. Export as PDF and apply.

Your work is saved automatically on your device, so you can close the app and continue later.

## Optional: AI writing help

If you want a hand polishing your wording, you can add your own Gemini API key (or any OpenAI-compatible endpoint) in Settings to rewrite bullets, draft summaries, tailor your resume to a job post, and generate cover letters. This is completely optional — everything else works offline. Your key stays only on your device, and requests go directly from your device to the provider you choose, only when you tap an AI button.

## Privacy

- No accounts, no tracking, no cloud storage.
- Resumes, cover letters, and settings are stored locally on your device.
- Nothing is uploaded anywhere unless you export/share a file yourself, or choose to use the optional AI features with your own key.

## For developers

CV Studio is built with Flutter (Kotlin/Android and Windows desktop).

```bash
flutter pub get
flutter run
```

Run `flutter create .` once after cloning to generate the platform folders (`windows/`, Gradle wrapper, etc.) for your local Flutter SDK — your `lib/` code and `pubspec.yaml` are preserved.

## FAQ

**Is CV Studio free?**
Yes — there are no accounts, subscriptions, or paywalled exports.

**Does it work offline?**
Yes. Everything works offline except the optional AI writer, which needs your own API key and an internet connection.

**Which devices are supported?**
Android 5.0 and newer, and 64-bit Windows 10/11.
