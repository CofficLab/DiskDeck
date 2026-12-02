# DiskDeck

DiskDeck 是一款专注的 macOS 磁盘工具：查看每个卷、每块内置磁盘、实时读写，以及 Blackmagic 风格的顺序读写测速。

📖 中文版 | [English](README.md)

[![Swift](https://img.shields.io/badge/Swift-6.0+-orange.svg)](https://swift.org)
[![macOS](https://img.shields.io/badge/macOS-14.0+-blue.svg)](https://developer.apple.com/macos/)
[![License](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

![DiskDeck — 专注的 macOS 磁盘工具](./docs/readme-preview-zh.webp)

## ✨ 功能特性

- **卷一览**：集中查看每个已挂载卷的容量、剩余空间与状态。
- **硬件信息**：查看内置磁盘以及每个卷背后的硬件细节。
- **实时读写**：实时观察读取与写入吞吐量变化。
- **顺序测速**：以 Blackmagic 风格测试顺序读写速度，使用临时文件测量，结束后自动删除。
- **本地优先**：卷与磁盘信息仅在本机读取，不会上传任何数据。
- **原生且模块化**：基于 SwiftUI 与插件化内核构建，新增磁盘工具无需改动整体结构。

## 📋 系统要求

- macOS 14.0+
- Xcode 16.0+
- Swift 6.0+

## 🛠 开发

```sh
open DiskDeck.xcodeproj   # 选择 DiskDeck scheme 运行
```

### 项目结构

- `DiskDeckApp/` —— App target、`DiskDeck-Info.plist`、资源与品牌清单
- `Packages/PluginDiskInfo/` —— 内置插件包（卷、硬件、实时读写、测速），与 Lumi 中的副本保持同步
- `docs/metadata/` —— App Store 元数据（描述、关键词、推广文本）
- `marketing/` —— App Store 元数据与截图源文件（README 横幅、宣传海报）

### 测试

每个包都有独立测试目标：

```sh
cd Packages/PluginDiskInfo && swift test
```

运行全部包的测试：

```sh
./scripts/test-all-packages.sh
```

校验 App Store 元数据与本地化：

```sh
python3 scripts/check-metadata.py
python3 scripts/check-localizations.py
```

运行全部脚本回归测试：

```sh
bash scripts/tests/test-bump-version.sh
bash scripts/tests/test-shell-scripts.sh
```

## 📄 许可证

本项目采用 GNU 通用公共许可证 v3.0（GPL-3.0）。查看 [LICENSE](LICENSE) 了解详情。

## 🌐 我们的其他项目

- [**Lumi**](https://github.com/CofficLab/Lumi) —— AI 驱动的 macOS 桌面助理
- [**Lode**](https://github.com/CofficLab/Lode) —— macOS 原生数据库管理器，支持 SQLite、MySQL、PostgreSQL 和 Redis
- [**GitOK**](https://github.com/CofficLab/GitOK) —— 全方位 Git 项目管理工具
- [**Wakey**](https://github.com/CofficLab/Wakey) —— 轻量级 macOS 状态栏助手
- [**Ticktone**](https://github.com/CofficLab/Ticktone) —— macOS 与 iOS 精准节拍器
