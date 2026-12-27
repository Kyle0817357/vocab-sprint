# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[Unreleased]: https://github.com/Kyle0817357/vocab-sprint/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Kyle0817357/vocab-sprint/releases/tag/v0.1.0
