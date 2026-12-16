<!-- LANGUAGE-LINKS:START -->
[English](../LANGUAGE_MODELS.md) · [한국어](../ko/LANGUAGE_MODELS.md) · [日本語](../ja/LANGUAGE_MODELS.md) · [简体中文](LANGUAGE_MODELS.md) · [繁體中文](../zh-Hant/LANGUAGE_MODELS.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2026 Dmitry Karasev and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

<a id="installing-and-managing-translation-language-models"></a>
# 下载和管理翻译语言

SwiftyCrow 在 Mac 上识别和翻译文字。需要哪些模型，取决于你在“**设置**”→“**翻译**”中选择的翻译模式。

<a id="quick-start"></a>
## 快速开始

如果看到“**无法翻译**”，请先检查当前的翻译模式。

1. 使用“**快速**”模式时，打开 Mac 的“**系统设置**”。
2. 选择“**通用**”→“**语言与地区**”。
3. 点按窗口底部附近的“**翻译语言…**”。
4. 下载源语言和目标语言，然后回到 SwiftyCrow 再试一次。

“**高质量**”模式需要 macOS 26.4 或更高版本。请确认已开启 Apple Intelligence，并且模型已就绪。

SwiftyCrow 不会自动切换模式。你可以在“**设置**”→“**翻译**”中更改。

<a id="understanding-translation-models"></a>
## 了解翻译模型

- **什么是翻译模型？** 它是 Mac 翻译文字时使用的数据。“快速”模式使用单独下载的语言，“高质量”模式使用随 Apple Intelligence 安装的模型。
- **需要联网吗？** 下载模型时需要联网。准备好后，文字识别和翻译都可以离线完成。
- **需要多少存储空间？** 下载大小因语言和模型而异。你可以在“系统设置”中移除不再使用的语言。
- **需要下载两种语言吗？** 使用“快速”模式时需要。例如，把英语翻译成中文需要下载英语和中文。

<a id="step-by-step-installation"></a>
<a id="downloading-languages-for-low-latency"></a>
## 为“快速”模式下载语言

<a id="via-system-settings-recommended"></a>
### 在“系统设置”中下载

1. 从苹果菜单中选择“**系统设置**”。
2. 在边栏中点按“**通用**”，然后点按“**语言与地区**”。
3. 向下滚动，点按“**翻译语言…**”。
4. 查看所需语言旁边的按钮或下载进度。
   - 如果显示“**下载**”，说明尚未安装该语言。
   - 如果显示“**移除**”，说明已安装该语言。仍要使用时，请保留它。
   - 如果显示进度条，说明正在下载。
5. 点按尚未安装的语言旁边的“**下载**”。
6. 等待两种语言下载完成。
7. 回到 SwiftyCrow，试着翻译一小段文字。

<a id="verify-installation"></a>
### 验证安装

在“**快速设置**”中，可以检查当前翻译模式能否用于所选的语言组合。

1. 从菜单栏打开“**快速设置**”，进入“**准备翻译**”这一步。
2. 选择目标语言和要检查的源语言。
3. 点按“**重新检查**”。在这里选择源语言不会更改应用的源语言设置。

<a id="choosing-which-languages-to-install"></a>
## 选择要安装的语言

**通常只翻译一种源语言时**
- 下载屏幕上常见的源语言。例如，阅读英文文档时需要下载英语。
- 如果想译成中文，还需要下载中文。

**使用“自动检测”时**
- 即使同一屏幕上有多种语言，SwiftyCrow 也会逐行检测源语言。
- 先下载目标语言和常用的源语言。
- 其他语言可以等用到时再下载。

**语言组合示例**
- 英语 → 中文、日语、韩语、西班牙语、法语、德语
- 可用语言取决于 macOS 版本和翻译模式。

<a id="troubleshooting"></a>
## 故障排查

<a id="unable-to-translate-error-appears"></a>
<a id="swiftycrow-says-translation-unavailable"></a>
### 提示“无法翻译”时

请先阅读标题下方的说明。可能是还没下载所需语言、当前模式不支持该语言组合，或 Apple Intelligence 正在准备模型。

**解决方法**
1. 查看提示中的源语言和目标语言，也可以在 SwiftyCrow 的“**设置**”→“**语言**”中查看。
2. 使用“**快速**”模式时，点按“**打开语言与地区设置**”→“**翻译语言…**”，下载所需语言。
3. 使用“**高质量**”模式时，请在“系统设置”中确认已开启 Apple Intelligence，等模型准备好后再试。

<a id="translation-works-for-some-languages-but-not-others"></a>
### 只有部分语言可以翻译

不同模式支持的语言组合可能不同，也可能是还没下载所需的模型。

**解决方法**
- 打开 SwiftyCrow 设置（`⌘,`），检查源语言、目标语言和翻译模式。
- 如果当前模式不支持该组合，请尝试其他模式或语言。
- 如果“**自动检测**”识别的语言有误，请手动选择源语言后再试。

<a id="translation-framework-unavailable"></a>
<a id="high-fidelity-is-unavailable"></a>
### “高质量”模式不可用时

SwiftyCrow 可在 macOS 26 或更高版本上运行。“**高质量**”模式还需要支持 Apple Intelligence 的 Mac 和 macOS 26.4 或更高版本。

**检查 Mac 和 macOS 版本**
1. 从苹果菜单中选择“**关于本机**”，查看 macOS 版本。
2. 在“系统设置”中确认已开启 Apple Intelligence，且模型已就绪。
3. 如果无法使用 Apple Intelligence，请在 SwiftyCrow 中选择“**快速**”模式并下载所需语言。

<a id="out-of-disk-space-after-installing-models"></a>
### 安装模型后存储空间不足

下载的语言会占用 Mac 的存储空间。你可以单独移除不再使用的语言。

**解决方法**
1. 打开“**系统设置**”→“**通用**”→“**语言与地区**”→“**翻译语言…**”。
2. 点按不再需要的语言旁边的“**移除**”。
3. 使用同一翻译模型的其他应用也可能需要重新下载该语言。
4. 以后需要时，可以在同一列表中重新下载。

<a id="slow-translation-or-low-latency-vs-high-fidelity"></a>
<a id="choosing-a-translation-mode-and-reducing-delays"></a>
### 选择翻译模式，缩短等待时间

在“**设置**”→“**翻译**”中选择“**翻译模式**”。
- 默认的“**快速**”模式适合阅读短消息或经常变化的文字。
- “**高质量**”模式使用 Apple Intelligence，译文可能更自然，具体效果因原文而异。

> 在 **macOS 26.0 至 26.3** 上，“快速”模式使用 Apple 翻译的默认模型。“高质量”模式需要 macOS 26.4 或更高版本，且 Apple Intelligence 已就绪。

如果缺少模型或不支持所选语言组合，SwiftyCrow 会说明原因，并保留你的选择。你可以在设置中手动切换模式。

即使 Apple Intelligence 已就绪，使用“快速”模式仍需单独下载源语言和目标语言。

**如果翻译耗时较长**
1. 在“**设置**”→“**翻译**”中试试“**快速**”模式。
2. 如果隔一段时间再用时文字识别较慢，可以在同一页面开启“**保持文字识别就绪**”。SwiftyCrow 会定期识别内置示例文字，不会截取屏幕，但可能会增加耗电量。
3. 如果页面上的文字很多，试着只选择想读的段落。文字较多时，两种模式都可能需要几秒钟。

<a id="feedback"></a>
## 反馈

**如果仍然无法下载模型或翻译文字**
1. 在 [SwiftyCrow 的 GitHub Issues](https://github.com/PangMo5/SwiftyCrow/issues) 中查看是否有人报告过类似问题。
2. 报告问题时，请提供 macOS 版本、翻译模式、源语言、目标语言和完整的错误信息。
3. 请说明下载是否已完成。请勿上传包含个人信息的文字或截图。

<a id="reading-difficult-sources"></a>
## 代码、漫画等难以识别的内容

识别为代码或标识符的部分会保留屏幕上的原样。“**复制原文**”使用文字识别结果，因此使用复制的代码前，请仔细核对名称和符号。

如果多个词可能识别有误，或同一行中混用不同文字导致识别结果不确定，SwiftyCrow 会提醒你对照原文。应用不会自动更正拼写。文字过小、模糊、因图片压缩而失真，或术语有歧义时，译文仍可能出错。

翻译漫画时，SwiftyCrow 会根据对话气泡的边界区分相邻的台词，并保留竖排和旋转文字的阅读顺序。遇到带图案的背景时，应用会参考周围的颜色和纹理来覆盖原文，因此无法完全还原被文字遮挡的画面。
