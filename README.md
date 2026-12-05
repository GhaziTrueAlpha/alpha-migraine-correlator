# Migraine Lens - Offline Trigger Risk Diary

Migraine sufferers are told to keep a diary but rarely get a clear signal back from weeks of notes. This offline Flutter app logs daily pain severity, sleep hours, and common triggers, then compares attack risk on trigger days against non-trigger days with a minimum-sample guard. A custom-painted risk-difference chart ranks the strongest signals, while the diary file stays on the device in a zero-plugin JSON format.

**Stack:** Web/Mobile Dev - Flutter  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Offline daily migraine log with severity, sleep hours, and eight toggleable triggers
- Per-trigger risk difference with reliability gating and plain-language top signal card
- CustomPainter horizontal risk bars with signed color coding and zero axis
- File-backed JSON diary with corrupt-file recovery, validation clamps, and Dart tests

## Quick start
```bash
From the project root run "flutter pub get", "flutter test", and "flutter run". The app seeds ten sample days on first launch so the chart is immediately visible; use the Log day button to add entries and swipe a diary row left to delete it.
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `lib/charts.dart`
- `lib/correlation.dart`
- `lib/main.dart`
- `lib/models.dart`
- `lib/store.dart`
- `pubspec.yaml`
- `test/correlation_test.dart`
- `test/store_test.dart`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
