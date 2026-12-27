# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.0] - 2026-12-27

### Added

- Three self-authored 84-word sample banks: elementary core, middle-school core, and high-school / CET-4 foundation, each with IPA, Chinese gloss, unit 1–3, and group 1–12.
- Wordbank Manager and Import Center with bank switching, mastery percentages, custom-bank deletion, an Excel-friendly UTF-8 BOM CSV template, and CSV / TSV / JSON preview before import.
- Classroom print center with bank and scope selection, 2-column dictation sheets plus an optional answer key, and 7-word anti-forgetting strips with review checkboxes.
- Learning report, Top-10 hard-word list, one-tap reinforcement, parent/teacher summary copy, TTS rate and auto-play settings, and full local JSON backup/restore.
- Unit tests for import parsing, bank integrity, PDF output, backup round-trip, and report text, plus responsive layout checks at 412×915, 800×1280, and 1280×800.

### Changed

- Home dashboard now opens the wordbank manager and learning report from the header without adding a fifth navigation tab.
- Bundled sample data uses the elementary 84-word bank as the default classroom set.

## [0.2.0] - 2026-12-27

### Changed

- Polished the classroom UI with a light Material 3 theme, adaptive navigation, and workflow screens for familiar-word screening, 7-word shuttle teaching, shuffle drills, unit checks, and spaced review.
- Added responsive layout tests for phone, tablet, and desktop viewports, plus README screenshots of the updated screens.

## [0.1.0] - 2026-12-27

### Added

- Initial Windows and Android Flutter app for open 7-28-168 vocabulary sprint sessions.
- CSV/JSON word-bank import, including a self-authored 84-word sample bank.
- Familiar-word filter, 3-tap teaching cards, 7-word shuttle loop, and progressive shuffle review from 7 to 84 words.
- Unit word check, mistake queue, and offline SQLite spaced repetition at 5m, 30m, 12h, 1d, 2d, 4d, 7d, and 15d.
- Progress dashboard and printable bilingual PDF word strips plus an 84-word dictation sheet.
- GitHub Actions builds for analyze/test, Android APK, and Windows zip.
- Tag-triggered GitHub Release workflow that publishes `vocab-sprint-android.apk` and `vocab-sprint-windows.zip`.

[0.3.0]: https://github.com/Kyle0817357/vocab-sprint/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/Kyle0817357/vocab-sprint/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/Kyle0817357/vocab-sprint/releases/tag/v0.1.0
