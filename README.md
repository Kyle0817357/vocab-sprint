# Vocab Sprint

**English** · An open-source vocabulary sprint and spaced-review tool for Windows and Android.  
**中文** · 面向 Windows 与 Android 的开源单词速记与间隔复习工具。

Vocab Sprint helps learners and tutors run a structured memorization session: screen familiar words, teach each new word with a 3-tap card, cycle a 7-word shuttle loop, then expand randomized review from 7 to 84 words. Progress, mistakes, and review dates stay on the device in SQLite.

Vocab Sprint 帮助学习者和陪练老师完成结构化速记：先筛选熟词，再用三击卡片教学，接着做 7 词折返跑，并把乱序混推从 7 词扩展到 84 词。进度、错词和复习日期都保存在本机 SQLite 中。

## Screenshots / 界面预览

| Home dashboard · 首页看板 | Phone dashboard · 手机首页 |
| --- | --- |
| ![Home dashboard on desktop](docs/screenshots/home_desktop.png) | ![Home dashboard on phone](docs/screenshots/home_phone.png) |

| 7-word shuttle · 折返跑教学 | Spaced review · 间隔复习 |
| --- | --- |
| ![Seven-word shuttle session](docs/screenshots/session_shuttle_desktop.png) | ![Spaced review stage](docs/screenshots/review_phone.png) |

| Wordbank import · 词库导入 | Print center · 打印中心 |
| --- | --- |
| ![Wordbank manager on desktop](docs/screenshots/import_desktop.png) | ![Print center on desktop](docs/screenshots/print_desktop.png) |

| Learning report · 学情报告 |
| --- |
| ![Learning report on phone](docs/screenshots/report_phone.png) |

## Pedagogy / 教学法

The engine follows a public, classroom-friendly memory workflow:

1. **7-28-168 structure / 结构** — 7 words per group, 4 groups per unit (28), 6 units per lesson (168).
2. **Familiar-word filter / 熟词筛选** — at the start of each 28-word unit, mark words the learner can already pronounce and explain.
3. **3-tap card / 三击教学** — tap 1 plays pronunciation, tap 2 shows the Chinese meaning, tap 3 hides the meaning for active recall. Tutor and self-study modes share the same card.
4. **7-word shuttle / 折返跑** — introduce words one by one while cycling back through earlier words, then finish with a full-group pass.
5. **Progressive shuffle / 乱序混推** — randomized rapid review across 7 → 14 → 28 → 42 → 84 words, with accuracy and misses.
6. **Unit check & mistake queue / 单词检查与错词本** — mark unmastered words; they move to the front of review.
7. **Spaced repetition / 抗遗忘复习** — offline intervals of 5m, 30m, 12h, 1d, 2d, 4d, 7d, 15d.
8. **Printables / 打印** — classroom dictation sheets with an optional answer key, plus 7-word anti-forgetting strips.
9. **Wordbank manager / 词库管理** — switch among three built-in 84-word sample banks or import CSV / TSV / JSON after a preview.
10. **Learning report / 学情报告** — mastery, streak, Top-10 hard words, parent summary copy, speech settings, and local JSON backup.

This repository implements the open pedagogy and software engine only. Bring your own word lists.

## Architecture / 架构

```mermaid
flowchart TB
  UI[Flutter UI<br/>Home / Learn / Review / Print]
  CTRL[AppController]
  ENG[Engines<br/>grouping · shuttle · shuffle · SRS · importer]
  TTS[TTS / optional audio]
  PDF[PDF export]
  DB[(SQLite)]
  BANK[CSV / TSV / JSON word banks]

  UI --> CTRL
  CTRL --> ENG
  CTRL --> TTS
  CTRL --> PDF
  CTRL --> DB
  BANK --> ENG
  ENG --> DB
```

| Layer | Path | Role |
| --- | --- | --- |
| UI | `lib/screens`, `lib/widgets` | Session screens and the 3-tap card |
| State | `lib/state/app_controller.dart` | Session flow, stats, persistence |
| Engines | `lib/core` | 7-28-168 grouping, shuttle, shuffle, SRS, import |
| Data | `lib/data` | Models, SQLite store, in-memory test store |
| Assets | `assets/wordbanks` | Three open 84-word sample banks |

## Word-bank format / 词库格式

### CSV

Header row required. Extra columns are ignored.

```csv
word,phonetic,meaning,unit,group
apple,/ˈæpl/,苹果,1,1
river,/ˈrɪvər/,河流,1,1
```

The downloadable template starts with a UTF-8 BOM so Windows Excel keeps Chinese glosses readable. TSV files with the same columns are also accepted.

Accepted header aliases:

- `english` / `word` / `en`
- `chinese` / `meaning` / `zh` / `cn`
- `phonetic` / `ipa`
- `unit` / `group` (optional)
- `audio` (optional file path or URL)
- `tag` (optional)

### JSON

```json
{
  "name": "My bank",
  "words": [
    {
      "english": "apple",
      "chinese": "苹果",
      "phonetic": "/ˈæpl/",
      "audio": "",
      "tag": "everyday"
    }
  ]
}
```

A bare JSON array of word objects is also accepted. `english` and `chinese` are required.

Three bundled sample banks ship with the app, each containing 84 self-authored words in 3 units / 12 groups:

- `assets/wordbanks/elementary_core.json` — 小学核心基础（示例 84 词）
- `assets/wordbanks/middle_school_core.json` — 初中高频核心（示例 84 词）
- `assets/wordbanks/high_school_cet4.json` — 高中与四级基础（示例 84 词）

`sample_open_bank.json` remains as an alias of the elementary bank.

## Download / 下载

Prebuilt packages are published on the [GitHub Releases](https://github.com/Kyle0817357/vocab-sprint/releases) page:

- `vocab-sprint-windows.zip` — unzip and run `vocab_sprint.exe`
- `vocab-sprint-android.apk` — install on an Android device

预编译安装包发布在 [GitHub Releases](https://github.com/Kyle0817357/vocab-sprint/releases) 页面：下载 Windows 压缩包后运行 `vocab_sprint.exe`，或安装 Android 的 `.apk`。

Maintainers can publish a release by pushing a `v*` tag (for example `v0.1.0`) or by running the **Release** workflow with that tag. The workflow analyzes, tests, builds both packages, and attaches them to the GitHub Release.

## Build locally / 本地构建

Requirements: Flutter 3.50+ (Dart 3.14+), Android SDK for APK, Visual Studio 2022 with Desktop C++ for Windows.

```bash
flutter pub get
flutter test
flutter analyze

# Android
flutter build apk --release

# Windows (on a Windows host)
flutter build windows --release
```

The Windows release bundle is written to `build/windows/x64/runner/Release/` and includes `vocab_sprint.exe`.

## Project layout

```
lib/                 Flutter application
assets/wordbanks/    Sample CSV/JSON banks for elementary, middle school, and CET-4
assets/fonts/        Noto Sans SC for PDF Chinese
test/                Unit and widget tests
android/ windows/    Platform runners
.github/workflows/   Analyze, test, APK, Windows zip, and GitHub Releases
```

## Roadmap / 路线图

**v0.3 (this release)**  
Three built-in 84-word banks, Excel-friendly import preview, classroom print center, learning report, parent summary, speech settings, and local JSON backup/restore.

**v0.2**  
Material 3 classroom UI, adaptive navigation, and responsive phone / tablet / desktop layouts.

**v0.1**  
Local import, 7-28-168 sessions, familiar filter, 3-tap cards, shuttle loop, progressive shuffle, unit check, spaced review, dashboard, PDF export.

**Next**  
On-device dictation mode, three-pass review reading, additional openly licensed banks.

**Later**  
Practice games, pronunciation scoring, multi-device sync.

## License

MIT. See [LICENSE](LICENSE). The bundled Noto Sans SC font is licensed under the SIL Open Font License; see `assets/fonts/OFL.txt`.

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md).
