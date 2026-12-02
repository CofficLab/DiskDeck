# DiskDeck

DiskDeck is a focused macOS disk utility: every volume, every internal drive, live I/O, and a Blackmagic-style sequential read/write speed test.

📖 [中文版](README_zh.md) | English

[![Swift](https://img.shields.io/badge/Swift-6.0+-orange.svg)](https://swift.org)
[![macOS](https://img.shields.io/badge/macOS-14.0+-blue.svg)](https://developer.apple.com/macos/)
[![License](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

![DiskDeck — a focused disk utility for macOS](./docs/readme-preview-en.webp)

## ✨ Features

- **Volumes at a glance**: See every mounted volume with capacity, free space and health in one place.
- **Hardware details**: Inspect the internal drive and the hardware backing each volume.
- **Live I/O**: Watch read and write throughput update in real time.
- **Sequential speed test**: Measure sequential read and write speed with a Blackmagic-style test, using a temporary file that is removed automatically afterwards.
- **Local by design**: Volume and disk information is read on your Mac and never uploaded.
- **Native and modular**: Built with SwiftUI on a plugin-based kernel, so new disk tools can be added without reshaping the app.

## 📋 Requirements

- macOS 14.0+
- Xcode 16.0+
- Swift 6.0+

## 🛠 Development

```sh
open DiskDeck.xcodeproj   # select the DiskDeck scheme and run
```

### Project layout

- `DiskDeckApp/` — app target, `DiskDeck-Info.plist`, assets and brand manifest
- `Packages/PluginDiskInfo/` — vendored plugin package (volumes, hardware, live I/O, speed test); kept in sync with the Lumi copy
- `docs/metadata/` — App Store metadata (description, keywords, promotional text)
- `marketing/` — App Store metadata and screenshot sources (README hero, posters)

### Tests

Each package has its own test target:

```sh
cd Packages/PluginDiskInfo && swift test
```

Run every package's suite:

```sh
./scripts/test-all-packages.sh
```

Validate App Store metadata and localizations:

```sh
python3 scripts/check-metadata.py
python3 scripts/check-localizations.py
```

Run all script regressions:

```sh
bash scripts/tests/test-bump-version.sh
bash scripts/tests/test-shell-scripts.sh
```

## 📄 License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE) for details.

## 🌐 Our Other Projects

- [**Lumi**](https://github.com/CofficLab/Lumi) — AI-powered personal desktop assistant for macOS
- [**Lode**](https://github.com/CofficLab/Lode) — Native macOS database manager for SQLite, MySQL, PostgreSQL, and Redis
- [**GitOK**](https://github.com/CofficLab/GitOK) — Comprehensive Git project management tool
- [**Wakey**](https://github.com/CofficLab/Wakey) — Lightweight macOS status bar assistant
- [**Ticktone**](https://github.com/CofficLab/Ticktone) — Precise metronome for macOS and iOS
