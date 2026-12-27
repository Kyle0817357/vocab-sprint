<div align="center">

<img src="docs/assets/banner.png" alt="Vocab Sprint · 单词速记" width="100%" />

**Windows 与 Android 离线单词速记：7 词折返跑、8 阶段间隔复习、课堂默写纸一次完成。**  
**Offline vocabulary sprint for Windows and Android: 7-word shuttle, 8-stage spaced review, and printable dictation sheets.**

[![GitHub release](https://img.shields.io/github/v/release/Kyle0817357/vocab-sprint?label=release&color=065F46)](https://github.com/Kyle0817357/vocab-sprint/releases/latest)
[![CI status](https://img.shields.io/github/actions/workflow/status/Kyle0817357/vocab-sprint/build.yml?branch=main&label=CI&color=0F766E)](https://github.com/Kyle0817357/vocab-sprint/actions/workflows/build.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20%7C%20Android-0EA5E9)](https://github.com/Kyle0817357/vocab-sprint/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-D97706)](LICENSE)

**[⬇️ 下载最新版 (v0.3.0)](https://github.com/Kyle0817357/vocab-sprint/releases/latest)** · **[🌐 产品主页](https://kyle0817357.github.io/vocab-sprint/)** · **[📖 快速开始](#quick-start)** · **[🐛 问题反馈](https://github.com/Kyle0817357/vocab-sprint/issues)**

</div>

Vocab Sprint 帮助学习者和陪练老师完成结构化速记：先筛选熟词，再用三击卡片教学，接着做 7 词折返跑，并把乱序混推从 7 词扩展到 84 词。进度、错词和复习日期都保存在本机 SQLite 中。词库、打印和学情报告同样离线可用。

Vocab Sprint helps learners and tutors run a structured memorization session: screen familiar words, teach each new word with a 3-tap card, cycle a 7-word shuttle loop, then expand randomized review from 7 to 84 words. Progress, mistakes, and review dates stay on the device.

## 界面预览 · Feature showcase

<table>
  <tr>
    <td width="62%" align="center">
      <img src="docs/screenshots/home_desktop.png" alt="Windows 首页看板" />
    </td>
    <td width="38%" align="center">
      <img src="docs/screenshots/home_phone.png" alt="Android 首页看板" />
    </td>
  </tr>
  <tr>
    <td align="center"><b>Windows 首页看板</b><br/>今日课程、掌握进度与 7 日打卡</td>
    <td align="center"><b>Android 首页看板</b><br/>同一套课堂数据，手机随时继续</td>
  </tr>
  <tr>
    <td width="62%" align="center">
      <img src="docs/screenshots/session_shuttle_desktop.png" alt="7 词折返跑教学" />
    </td>
    <td width="38%" align="center">
      <img src="docs/screenshots/review_phone.png" alt="间隔复习" />
    </td>
  </tr>
  <tr>
    <td align="center"><b>7 词折返跑</b><br/>三击卡片：发音 → 释义 → 主动回忆</td>
    <td align="center"><b>8 阶段间隔复习</b><br/>5m · 30m · 12h · 1d · 2d · 4d · 7d · 15d</td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/import_desktop.png" alt="词库导入" />
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/print_desktop.png" alt="打印中心" />
    </td>
  </tr>
  <tr>
    <td align="center"><b>词库管理与导入</b><br/>3 套分级词库，Excel 友好的 UTF-8 BOM CSV</td>
    <td align="center"><b>打印中心</b><br/>84 词默写纸、答案页与 7 词抗遗忘条</td>
  </tr>
  <tr>
    <td width="38%" align="center">
      <img src="docs/screenshots/report_phone.png" alt="学情报告" />
    </td>
    <td width="62%" align="center">
      <img src="docs/screenshots/shuffle_phone.png" alt="乱序混推" />
    </td>
  </tr>
  <tr>
    <td align="center"><b>学情报告</b><br/>掌握率、高频错词与家长反馈一键复制</td>
    <td align="center"><b>乱序混推</b><br/>7 → 14 → 28 → 42 → 84 渐进抽查</td>
  </tr>
</table>

## 课堂学习闭环 · Pedagogy flow

```mermaid
flowchart LR
  A[熟词筛选] --> B[7 词三击与折返跑]
  B --> C[7→14→28→42→84 渐进乱序]
  C --> D[单元检查]
  D --> E[8 阶段间隔复习 5m–15d]
  E --> F[PDF 默写单与学情反馈]
```

1. **7-28-168 结构** — 每组 7 词，每单元 4 组（28 词），每课 6 单元（168 词）。
2. **熟词筛选** — 每个 28 词单元开始前，先标出会读、会讲的熟词。
3. **三击卡片** — 第一击发音，第二击显示中文，第三击隐藏释义做主动回忆。陪练与自学共用同一张卡片。
4. **7 词折返跑** — 逐词引入，并不断折返前面的词，最后整组过关。
5. **乱序混推** — 按 7 → 14 → 28 → 42 → 84 扩大随机抽查，记录正确率与错词。
6. **单元检查与错词本** — 未掌握的词进入复习队列前端。
7. **抗遗忘复习** — 离线间隔 5m、30m、12h、1d、2d、4d、7d、15d。
8. **打印与反馈** — 课堂默写纸、可选答案页、7 词抗遗忘条，以及可复制的学情摘要。

本仓库只实现公开教学法与软件引擎。请使用自有或开放许可词表。

## 为什么选择 Vocab Sprint

| 能力 | Vocab Sprint | 常见单词记忆工具 |
| --- | --- | --- |
| 离线优先 | 进度、错词、复习计划保存在本机 SQLite | 多数依赖账号与云同步 |
| 双端课堂 | Windows `.exe` + Android `.apk` | 常见为单一手机 App 或网页 |
| 7 词折返跑 | 内置课堂折返跑与三击卡片 | 多为孤立闪卡或列表背诵 |
| 词库导入 | Excel 友好 UTF-8 BOM CSV / TSV / JSON，导入前预览 | 导入格式受限，中文易乱码 |
| 纸笔闭环 | A4 默写纸 + 答案页 + 7 词抗遗忘条 | 通常缺少可打印课堂材料 |
| 数据备份 | 本地 JSON 备份 / 恢复 | 导出能力弱或绑定账号 |
| 许可 | MIT 开源，可自托管与二次开发 | 多为闭源订阅产品 |

## 下载 · Download

预编译安装包发布在 [GitHub Releases](https://github.com/Kyle0817357/vocab-sprint/releases/latest)：

- [`vocab-sprint-windows.zip`](https://github.com/Kyle0817357/vocab-sprint/releases/latest/download/vocab-sprint-windows.zip) — 解压后运行 `vocab_sprint.exe`
- [`vocab-sprint-android.apk`](https://github.com/Kyle0817357/vocab-sprint/releases/latest/download/vocab-sprint-android.apk) — 在 Android 设备上安装

产品介绍页：[https://kyle0817357.github.io/vocab-sprint/](https://kyle0817357.github.io/vocab-sprint/)

维护者可通过推送 `v*` 标签（例如 `v0.3.0`）或手动运行 **Release** workflow 发布安装包。该流程会执行分析、测试，并构建 Windows 与 Android 两个包。

## 快速开始 · Quick Start

<a id="quick-start"></a>

Requirements: Flutter 3.50+ (Dart 3.14+), Android SDK for APK, Visual Studio 2022 with Desktop C++ for Windows.

```bash
flutter pub get
flutter test
flutter analyze
flutter run
```

```bash
# Android
flutter build apk --release

# Windows (on a Windows host)
flutter build windows --release
```

Windows 发布目录为 `build/windows/x64/runner/Release/`，其中包含 `vocab_sprint.exe`。

## 架构 · Architecture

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

## 词库格式 · Word-bank format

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

## 项目结构 · Project layout

```
lib/                 Flutter application
assets/wordbanks/    Sample CSV/JSON banks for elementary, middle school, and CET-4
assets/fonts/        Noto Sans SC for PDF Chinese
docs/                Screenshots, brand assets, and GitHub Pages landing page
test/                Unit and widget tests
android/ windows/    Platform runners
.github/workflows/   Analyze, test, APK, Windows zip, GitHub Releases, and Pages
```

## 路线图 · Roadmap

- **v0.1** ✅ 本地导入、7-28-168 课堂流程、熟词筛选、三击卡片、折返跑、乱序混推、单元检查、间隔复习、进度看板、PDF 导出
- **v0.2** ✅ Material 3 课堂界面、自适应导航、手机 / 平板 / 桌面响应式布局
- **v0.3** ✅ 三套 84 词分级词库、Excel 友好导入预览、打印中心、学情报告、家长摘要、朗读设置、本地 JSON 备份恢复
- **v0.4** 计划中：设备端默写模式、三遍复习朗读、更多开放许可词库

更后续方向包括练习游戏、发音评分与多设备同步。

## English summary

Vocab Sprint is an MIT-licensed Flutter app for structured vocabulary memorization on Windows and Android. It implements a public classroom loop: familiar-word screening, 3-tap teaching cards, a 7-word shuttle, progressive shuffle from 7 to 84 words, unit checks, and offline spaced repetition at 5m, 30m, 12h, 1d, 2d, 4d, 7d, and 15d.

v0.3.0 adds three self-authored 84-word sample banks, an Excel-friendly import preview, printable A4 dictation sheets with an optional answer key, a learning report, and local JSON backup. All study data stays on device in SQLite. Bring your own openly licensed word lists.

- Download: [latest release](https://github.com/Kyle0817357/vocab-sprint/releases/latest)
- Product page: [https://kyle0817357.github.io/vocab-sprint/](https://kyle0817357.github.io/vocab-sprint/)
- Quick start: `flutter pub get` → `flutter test` → `flutter run`

## 贡献与许可 · Contributing / License

MIT. See [LICENSE](LICENSE). The bundled Noto Sans SC font is licensed under the SIL Open Font License; see `assets/fonts/OFL.txt`.

欢迎提交 Issue 与 Pull Request。请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。请勿提交第三方教培品牌、销售话术或受版权保护的教材词表。
