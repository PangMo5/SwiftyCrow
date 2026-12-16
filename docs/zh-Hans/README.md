<!-- LANGUAGE-LINKS:START -->
[English](../../README.md) · [한국어](../ko/README.md) · [日本語](../ja/README.md) · [简体中文](README.md) · [繁體中文](../zh-Hant/README.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

<a id="swiftycrow"></a>
# SwiftyCrow <img src="../../Resources/Marketing/app-icon.png" align="right" height="128" />

[![最新版本](https://img.shields.io/github/v/release/PangMo5/SwiftyCrow?sort=semver)](https://github.com/PangMo5/SwiftyCrow/releases/latest) [![下载](https://img.shields.io/github/downloads/PangMo5/SwiftyCrow/total)](https://github.com/PangMo5/SwiftyCrow/releases) ![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue) [![许可证：AGPL-3.0-only](https://img.shields.io/badge/License-AGPL--3.0--only-blue.svg)](../../LICENSE)

一款在 Mac 本机识别和翻译屏幕文字的应用。

选取屏幕上的区域或窗口，就能翻译其中的文字。用截图翻译保存或复制结果，或开启实时翻译，阅读不断更新的内容。SwiftyCrow 直接在 Mac 上识别和翻译文字，无需账号或云端 API。

<a id="see-swiftycrow-in-action"></a>
## SwiftyCrow 使用示例

[![观看实时翻译如何显示码头变更通知](../../DemoLab/Edits/media/zh-Hans/tour.jpg)](https://swiftycrow.pangmo5.dev/zh-Hans/#demo-tour)

末班渡轮换了码头。选取一次通知区域，读完更新后的通知，直接点按翻译后的按钮查看步行路线。下方视频还展示了如何翻译相机说明书、会议中共享的表格、视频字幕、游戏对白和竖排杂志。

<a id="why-swiftycrow"></a>
## 为什么选择 SwiftyCrow？

图片里的文字、视频字幕或应用中的某些内容往往无法选中复制。SwiftyCrow 直接读取屏幕上的文字，你可以留在原应用里看译文。

- **直接翻译屏幕文字** 选择需要翻译的区域即可，不必先保存文件或把文字复制到其他应用。
- **按需选择** 翻译当前画面时用截图翻译。要阅读不断更新的内容，就用实时翻译。
- **保存和复制** 可以保存或复制翻译后的图片，也可以只复制原文或译文。

<a id="features"></a>
## 主要功能

<a id="capture-and-reuse"></a>
### 截图翻译

<a href="https://swiftycrow.pangmo5.dev/zh-Hans/#demo-capture"><img align="right" src="../../DemoLab/Edits/media/zh-Hans/capture.jpg" width="160" alt="" /></a>

- **选择区域或窗口** 拖动选择区域。要截取整个窗口，按下**空格键**后点按窗口。
- **在截图中阅读** 截图窗口会按原图的排版显示译文。
- **缩放和适合窗口** 放大查看小字，也可以让整张图片适合窗口大小。缩放比例为 100% 时，一个图像像素对应一个屏幕像素。
- **保存和复制** 将翻译后的图片保存为 PNG，或复制图片、原文或译文。即使放大或移动了图片，保存和复制的仍是原始分辨率的完整图片。

<br clear="right" />

<a id="read-a-shared-screen"></a>
### 阅读共享屏幕上的表格

<a href="https://swiftycrow.pangmo5.dev/zh-Hans/#demo-work"><img align="right" src="../../DemoLab/Edits/media/zh-Hans/work.jpg" width="160" alt="" /></a>

- **截取表格** 会议中即使不能选中共享文档的文字，也可以截取表格。在同一行查看任务、负责团队和进度。

<br clear="right" />

<a id="follow-changing-content"></a>
### 实时翻译

<a href="https://swiftycrow.pangmo5.dev/zh-Hans/#demo-live"><img align="right" src="../../DemoLab/Edits/media/zh-Hans/live.jpg" width="160" alt="" /></a>

- **自动更新译文** 只需选择一次区域或窗口，新出现的文字也会自动翻译。
- **继续操作原应用** 在译文上点按或滚动，仍然可以操作原应用。
- **暂停和继续** 点按“**实时**”暂停或继续翻译。点按 **×** 关闭。
- **回到上次选择的区域** 隐藏译文后，截图和翻译都会停止。再次显示时无需重新选择区域。遇到相同文字时，SwiftyCrow 可以沿用之前的译文。

<br clear="right" />

<a id="keep-the-original-in-view"></a>
#### 对照原文阅读

<a href="https://swiftycrow.pangmo5.dev/zh-Hans/#demo-compare"><img align="right" src="../../DemoLab/Edits/media/zh-Hans/compare.jpg" width="160" alt="" /></a>

- **选择显示位置** 可以在原文上显示译文，也可以在独立窗口中阅读。
- **在游戏旁边阅读对白** 译文会在独立窗口中更新，不会挡住游戏画面。演示使用了在“设置”→“快捷键”中自定义的快捷键 ⌃⌥M。

<br clear="right" />

<a id="read-images-and-documents"></a>
### 阅读图片和文档

<a href="https://swiftycrow.pangmo5.dev/zh-Hans/#demo-layout"><img align="right" src="../../DemoLab/Edits/media/zh-Hans/layout.jpg" width="160" alt="" /></a>

- **阅读顺序：** 按阅读顺序识别竖排日文、中文和多栏文字。
- **页面结构** 区分标题、正文、图片说明和边栏文字。
- **复制原文** 把杂志中的段落粘贴到笔记中。竖排文字也会按原来的阅读顺序复制。

<br clear="right" />

<a id="languages-and-translation"></a>
### 语言与翻译

- **选择语言** 从 macOS 支持的语言中选择源语言和目标语言，并下载所需的模型。如果画面中有多种语言，可将源语言设为“**自动检测**”，逐行识别语言。
- **选择翻译模式** 想更快看到译文，可以选择“**快速**”。如果 Mac 运行 macOS 26.4 或更高版本且已启用 Apple Intelligence，还可以选择“**高质量**”，让译文更自然。

<a id="interface-and-settings"></a>
### 界面与设置

- **菜单栏** 从菜单栏启动截图翻译或实时翻译。可以在设置中为这两个功能分别指定快捷键。
- **启动和更新** 可以设置是否在登录时启动，并选择自动检查更新的频率。
- **配置文件** 在应用中修改的设置会保存到 TOML 文件。直接编辑文件也会更新应用中的设置。

<a id="install"></a>
## 安装

需要 **macOS 26 或更高版本**。

**使用 Homebrew 安装**（推荐）

```sh
brew install --cask PangMo5/tap/swiftycrow
```

**直接下载** 从[发布页面](https://github.com/PangMo5/SwiftyCrow/releases/latest)下载并打开最新的 `.dmg` 文件，将 SwiftyCrow 拖到“应用程序”文件夹。每个版本都附有对应的源代码下载链接。

首次打开应用时，“快速设置”会引导你允许录制屏幕、下载语言并完成首次截图。打开“系统设置”前，SwiftyCrow 会保存当前步骤和所选语言。即使应用重新启动，也能从上次的步骤继续。你可以在“设置”→“通用”→“权限”中检查屏幕录制权限。

<a id="usage"></a>
## 使用方法

1. 打开“设置”（`⌘,`）→“语言”，选择**源语言**和**目标语言**。
2. 在菜单栏选择“**截图翻译**”或使用快捷键。拖动选取文字，或按下**空格键**后点按窗口。拖动标题栏可移动预览窗口。按 `⌘+` 和 `⌘−` 缩放，点按百分比或按 `⌘0` 让图片适合窗口大小。按 `⌘S` 保存，按 `⌘C` 复制图片，按 `⌘O` 复制原文，按 `⌘T` 复制译文，按 `Esc` 关闭。保存或复制图片时，会保留整张截图及其原始分辨率。
3. 点按“**实时翻译**”，选择区域或窗口。再次点按该按钮可以重新选择。点按“**实时**”暂停或继续翻译，按 `⌘C` 复制全部译文，点按 **×** 关闭。
4. 选择区域后，就能使用“实时翻译”旁的“**显示译文**”开关。关闭后会停止截图和翻译，重新打开后将在同一区域继续翻译。

首次安装后，按 ⇧⌘1 启动截图翻译，按 ⇧⌘2 选择实时翻译区域。可在“快速设置”中修改这两个快捷键。要更改保存、复制等其他快捷键，请前往“设置”→“快捷键”。

<a id="troubleshooting"></a>
## 故障排查

<a id="unable-to-translate-or-a-missing-model-hint"></a>
### 翻译失败或提示缺少模型

如果看到“**无法翻译**”，请查看详细信息。选择“**快速**”时，检查是否已下载所需语言。选择“**高质量**”时，检查 Apple Intelligence 是否已就绪。

**下载“快速”模式需要的语言**

1. 打开**系统设置** → **通用** → **语言与地区**。
2. 向下滚动，选择“**翻译语言…**”。
3. 点按源语言和目标语言旁的“**下载**”。使用“**自动检测**”时，请下载屏幕上可能出现的所有源语言。
4. 重新启动 SwiftyCrow 后再试。

在截图窗口或菜单栏中查看错误信息。实时翻译时，点按警告图标即可查看详情。点按“**打开语言与地区设置**”可在 Mac 的“翻译语言”中下载所需语言或移除不用的语言。点按“**打开设置**”可更改 SwiftyCrow 的翻译模式。

详情请参阅 [docs/LANGUAGE_MODELS.md](LANGUAGE_MODELS.md)。

<a id="configuration"></a>
## 配置

设置保存在 `~/.config/SwiftyCrow/config.toml` 中。`[languages]`、`[overlay]`、`[shortcuts]`、`[translation]` 和 `[updates]` 这几个表与应用中的设置项相对应。在应用中更改设置或直接编辑文件，修改都会同步到另一处。

有关所有配置项、默认值和快捷键写法，请参阅[配置指南](CONFIGURATION.md)。

<a id="development"></a>
## 开发

<a id="requirements"></a>
### 环境要求

- 包含 Swift 6.4.2 和 macOS 27.2 SDK 的 Xcode 27.2
- [mise](https://mise.jdx.dev)（通过 `.mise.toml` 管理 SwiftFormat 和构建任务）
- 用于版本控制的 [Jujutsu](https://docs.jj-vcs.dev)（`jj`）

<a id="building-from-source"></a>
### 从源码构建

```sh
export SWIFTYCROW_DEVELOPMENT_IDENTITY="Apple Development: YOUR_NAME (CERTIFICATE_ID)"
mise install               # installs the pinned SwiftFormat version
mise run generate          # resolves SPM dependencies
mise run build             # builds and signs the Debug app
mise run test              # runs the app tests through SwiftPM
open Package.swift         # opens the package in Xcode
```

项目使用 `.xcode-version` 指定的 Xcode 27.2。mise 只为此项目设置 `DEVELOPER_DIR`，不会改变系统默认的 Xcode。如果 shell 没有自动启用 mise，请使用 `mise exec -- swift ...`。构建时使用所选 Xcode 附带的 SDK，应用最低支持 macOS 26.0。

运行 `mise run format` 应用 Airbnb 样式，运行 `mise run format:check` 进行检查。上游配置的修订版本记录在 `.swiftformat` 中。

<a id="version-control"></a>
### 版本控制

在同一工作目录中配合使用 Git 和 `jj`，保留已有的 Git 历史和 GitHub 远程仓库设置。首次克隆后，先运行一次 `jj git init --colocate`，再运行 `jj bookmark track main@origin`。用 `jj status` 和 `jj diff` 查看更改，用 `jj new -m "description"` 开始新任务。任务书签以 `pangmo5/` 开头。用 `jj git fetch` 获取远程更新。

Debug 构建使用 Apple Development 证书签名。将 `SWIFTYCROW_DEVELOPMENT_IDENTITY` 设为证书名称或指纹。为 Debug 构建使用单独的套装 ID，并保持签名身份一致，有助于在重新构建后保留屏幕录制权限。将设置保存到 shell 配置文件或本地 `.mise.local.toml` 文件中。

```toml
[env]
SWIFTYCROW_DEVELOPMENT_IDENTITY = "Apple Development: YOUR_NAME (CERTIFICATE_ID)"
# Optional when several distribution certificates are installed:
# SWIFTYCROW_DISTRIBUTION_IDENTITY = "Developer ID Application: YOUR_NAME (TEAM_ID)"
```

`App/Info.plist` 中的公钥用于验证官方更新。如果你维护自己的分叉版本，请使用独立的更新源，并在打包应用时将 `SWIFTYCROW_SPARKLE_PUBLIC_ED_KEY` 设为对应的公钥。签名私钥应保存在仓库之外。

应用和网站都从 `VERSION` 读取版本号。运行 `mise run build release` 可构建支持 arm64 和 x86_64、使用 Developer ID 签名的通用应用。Debug 版本输出到 `DerivedData/Build/Products/Debug`，Release 版本输出到 `DerivedData/Build/Products/Release`。

<a id="localization-and-site-previews"></a>
### 本地化与网站预览

术语和写作风格请参阅 [docs/LOCALIZATION.md](../LOCALIZATION.md)。应用、文档和网站支持相同的五种语言。每次构建应用时，都会核对生成的文件是否与翻译资源一致。

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/Site
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/Site --port 8085
```

<a id="tech-stack"></a>
### 技术栈

- 使用 **Swift Package Manager** 管理应用模块、依赖项和测试。使用 Apple 工具打包和签名应用，无需 Xcode 项目。
- 使用 **TCA**（`swift-composable-architecture`）管理应用和截图状态，通过 `@DependencyClient` 注入依赖。
- 使用 **swift-sharing** 的 `fileStorage` 保存设置，使用 **swift-toml** 读写 TOML 文件。
- 使用 **Magnet** 注册全局快捷键，通过自定义输入框设置组合键。
- 应用内更新使用 **Sparkle**。
- 使用 **Apple Vision** 识别文字、**Apple 翻译**进行翻译、**ScreenCaptureKit** 截取屏幕。
- 使用 `.swiftformat` 中的 [Airbnb SwiftFormat](https://github.com/airbnb/swift) 配置统一源码格式。

<a id="support-development"></a>
## 支持开发

如果 SwiftyCrow 对你有帮助，可以请我喝杯咖啡，支持后续开发。

<a href="https://buymeacoffee.com/pangmo5"><img src="https://pangmo5.dev/buy-me-a-coffee.png" alt="Buy Me a Coffee" width="144"></a>

<a id="license"></a>
## 许可证

[GNU Affero General Public License v3.0 only](../../LICENSE) (`AGPL-3.0-only`). Copyright (C) 2021-2026 PangMo5.

分发修改后的版本时，必须以相同许可证提供对应的源代码。第 13 条还要求通过网络使用的修改版向远程用户提供对应源代码。

本 README 和 `docs/LANGUAGE_MODELS.md` 包含此前以 MPL-2.0 提交的文档贡献，按文件中的说明，仍可选择 [MPL-2.0](https://www.mozilla.org/MPL/2.0/) 或 AGPL-3.0-only 使用。项目于 2021 年采用 MIT 许可证，2026 年先转为 MPL-2.0，再转为 AGPL-3.0-only。

所用软件包的许可证和确切源码修订记录在 [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md) 中。该文件和许可证均包含在发布的应用包内。
