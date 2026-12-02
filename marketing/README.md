# 营销素材

DiskDeck 的商店素材：App Store 元数据与宣传截图。参考 Cisum / Wakey 的 `marketing` 目录结构。

## README 横幅

README 顶部的横幅同样用 HTML/CSS 复刻界面，再由无头 Chrome 截图：

- `src/readme/en.html`、`src/readme/zh.html` — 两种语言的页面（左侧文案 + Mac 窗口）
- `src/shared/readme.css` — 横幅版式；窗口样式复用 `src/shared/poster.css`
- `ReadmeImages/render.sh` — 渲染脚本，输出到仓库的 `docs/`：

| 文件 | 用于 |
| --- | --- |
| `docs/readme-preview-en.webp` | [README.md](../README.md) |
| `docs/readme-preview-zh.webp` | [README_zh.md](../README_zh.md) |

页面按 1400 × 700 的 CSS 画布排版，渲染时以 2 倍缩放截图为 2800 × 1400 的 PNG，再转码为 WebP（`cwebp -q 90`，缺失时回退 `sips`）。

```sh
cd marketing/ReadmeImages
./render.sh
```

依赖 Google Chrome。

## App Store 元数据

`AppStoreMetadata/` 存放各语言的商店文案（名称、副标题、关键词、宣传文本、描述）：

- [en.md](AppStoreMetadata/en.md) — 英文（en-US）
- [zh-Hans.md](AppStoreMetadata/zh-Hans.md) — 简体中文
- [zh-Hant.md](AppStoreMetadata/zh-Hant.md) — 繁体中文

内容源自 `docs/metadata/` 的历史文案（`check-metadata.py` 仍校验其中的关键词文件）。改文案时注意字段限值：名称 30 字符、副标题 30 字符、关键词 100 字节、宣传文本 170 字符、描述 4000 字符。

## App Store 截图

海报源文件位于 `src/`（静态 HTML/CSS 复刻 Mac 窗口），`AppStoreScreenshots/render.sh` 用无头 Chrome 将其截图为 App Store 宣传图。macOS 单平台，支持简体中文、繁体中文、英文三种语言，每种 4 张：

1. `01-overview` 总览：存储、实时活动与最近测速
2. `02-live-io` 实时 I/O 读写吞吐
3. `03-speed-test` Blackmagic 风格顺序测速
4. `04-volumes` 卷清单与硬件信息

### 输出目录与尺寸

| 目录 | 平台 | 尺寸 | App Store Connect 槽位 |
| --- | --- | --- | --- |
| `mac-<lang>/` | Mac | 2880 × 1800 | macOS 截图 |

`<lang>` 为 `hans`、`hant`、`en` 之一。

页面按 960 × 600 的 CSS 画布排版，渲染时以 3 倍缩放输出 2880 × 1800。输出目录已加入 `.gitignore`，需要时本地渲染。

### 渲染

```sh
cd marketing/AppStoreScreenshots
./render.sh
```

依赖 Google Chrome。

### 源文件（`src/`）

- `src/<lang>/mac/` — 各语言的海报页面，只放头部文案，界面由共享模拟器渲染
- `src/shared/poster.css` — 海报版式与 Mac 窗口样式
- `src/shared/poster.js` — Mac 窗口的 HTML 模拟器；界面文案按语言存放在 `PACKS`（`en` / `hans` / `hant`），支持总览、实时 I/O、顺序测速、卷四种视图
- `src/assets/diskdeck-icon.png` — 应用图标（品牌行）

新增一张海报：在 `src/<lang>/mac/` 下添加同名 HTML，并把文件名加进 `render.sh` 的 `posters` 数组；窗口文案加进 `poster.js` 的 `PACKS`。
