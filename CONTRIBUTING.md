# Contributing to Vocab Sprint

Thanks for helping improve this open-source vocabulary tool.

## Ground rules

- Keep the project free of third-party tutoring brand names, sales scripts, and proprietary word lists.
- Contribute original code, documentation, and openly licensed or self-authored vocabulary only.
- Prefer small, focused pull requests with tests for engine changes.

## Development setup

1. Install Flutter 3.50 or newer.
2. From the repository root:

```bash
flutter pub get
flutter analyze
flutter test
```

3. Run the app on a connected device or desktop host:

```bash
flutter run
```

Windows desktop builds must be produced on Windows. Android APKs can be built on Linux, macOS, or Windows with the Android SDK installed.

## What to work on

- Bug fixes in grouping, shuttle order, shuffle selection, import, or spaced repetition
- Accessibility and bilingual UI polish
- Additional openly licensed sample banks
- Documentation and CI reliability

## Pull requests

- Target `main`.
- Describe the user-facing change and how you verified it.
- Add or update unit tests for engine behavior.
- Add widget tests when a core screen changes.
- Confirm `flutter analyze` and `flutter test` pass locally.

## Word banks

Use the CSV/JSON format documented in the README. Do not submit copyrighted textbook lists or commercial course vocabularies.

## Code of conduct

Be respectful. Assume good intent. Keep discussion focused on the software and the open pedagogy.
