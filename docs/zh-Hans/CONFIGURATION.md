<!-- LANGUAGE-LINKS:START -->
[English](../CONFIGURATION.md) · [한국어](../ko/CONFIGURATION.md) · [日本語](../ja/CONFIGURATION.md) · [简体中文](CONFIGURATION.md) · [繁體中文](../zh-Hant/CONFIGURATION.md)
<!-- LANGUAGE-LINKS:END -->

<a id="configuration"></a>
# 配置

本指南以 `main` 分支为准。要查看已发布版本的配置，请在[版本标签列表](https://github.com/PangMo5/SwiftyCrow/tags)中选取对应版本，再打开此文件。

默认情况下，SwiftyCrow 将配置保存在以下文件中。

```
~/.config/SwiftyCrow/config.toml
```

如果设置了环境变量 `$XDG_CONFIG_HOME`，配置文件就位于 `$XDG_CONFIG_HOME/SwiftyCrow/config.toml`。SwiftyCrow 首次启动时会创建此文件，并在你更改设置时自动保存。应用运行期间，你也可以直接编辑文件，修改会自动生效。

配置文件按应用中的设置项分为以下几个表。

- **`[capture]`** 截取区域的时机
- **`[languages]`** 源语言和目标语言
- **`[overlay]`** 实时翻译的显示方式
- **`[shortcuts]`** 全局快捷键和截图窗口快捷键
- **`[translation]`** 翻译模式与文字识别
- **`[updates]`** 自动检查更新

上次选择的翻译区域会单独保存。

- 区域的位置和大小保存在 `~/Library/Application Support/SwiftyCrow/overlay-frame.json` 中。

<a id="shortcut-syntax"></a>
## 快捷键语法

快捷键采用 skhd 格式。用 `+` 连接修饰键，再输入 ` - ` 和主按键。没有修饰键时，直接填写按键名称。

```
cmd + shift - c
ctrl + alt - space
cmd + ctrl + shift + alt - z
```

可用的修饰键有 `cmd`、`ctrl`、`alt`（Option）和 `shift`。主按键可以是字母、数字、`tab`、`return`、`space`、方向键（`left`、`right`、`up`、`down`）或标点符号等。要清除快捷键，请将值设为空字符串。

实时翻译会根据画面变化自动调整截图频率。画面静止时会降低频率，并复用未变内容的识别结果。滚动停止后会立即重新检查。旧设置 `[capture].interval` 不再生效，下次保存时会移除。

<a id="capture"></a>
## `[capture]`

|键|类型|默认值|说明|
| --- | --- | --- | --- |
|`freezeBeforeSelection`|bool|`false`|默认在拖动结束时截取所选区域。在“设置”→“通用”中打开**选择区域时冻结屏幕**，即可在选择区域前截取所有显示器的画面。即使菜单或弹出窗口关闭，仍能选中其中的内容。选择窗口和实时翻译仍使用当前画面。|

<a id="languages"></a>
## `[languages]`

源语言和目标语言各有一个表。在 `code` 中填写 BCP 47 语言标签。源语言也可以使用自动检测。两种语言都需要在 Mac 上支持翻译，源语言还需支持文字识别。请下载所选翻译模式需要的模型。

```toml
[languages.source]
code = "auto"

[languages.target]
code = "ko-KR"
```

|键|类型|默认值|说明|
| --- | --- | --- | --- |
|`source.code`|string|`"auto"`|设置**源语言**。默认值 `"auto"` 表示逐行检测语言。要固定语言，请填写语言代码，例如 `"en-US"`。|
|`target.code`|string|系统语言|设置译文使用的**目标语言**，默认使用 Mac 的首选语言。|

<a id="overlay"></a>
## `[overlay]`

在菜单栏中点按“**实时翻译**”或使用 `liveOverlay` 快捷键，选择区域或窗口。再次点按该按钮即可重新选择。点按译文时可以操作原应用。点按控制按钮、可调整大小的边缘或已打开的提示框时，操作的是 SwiftyCrow。点按“**实时**”暂停或继续翻译，点按 **×** 关闭。

选择区域后，用 `toggleLiveOverlay` 快捷键或“**显示译文**”开关隐藏或显示译文。隐藏时会停止截图和翻译，再次显示时会在同一区域继续。选择区域之前，开关不可用，快捷键也不会生效。

|键|类型|默认值|说明|
| --- | --- | --- | --- |
|`hideOnHover`|bool|`false`|将鼠标指针移到译文上时，暂时隐藏译文，方便查看原文。|
|`liveMode`|string|`"inPlace"`|设为 `inPlace` 时，译文会显示在原文上。设为 `window` 时，原文上只留一条细边框标出所选区域，译文显示在独立窗口中。|

<a id="shortcuts"></a>
## `[shortcuts]`

使用上面的 skhd 格式填写快捷键。省略对应配置项时，截图翻译默认使用 ⇧⌘1，选择实时翻译区域默认使用 ⇧⌘2。已自定义的快捷键会保留。将值设为空字符串可清除快捷键，包括默认快捷键。

使用其他应用时也能使用**全局快捷键**。

|键|操作|
| --- | --- |
|`selectRegion`|拖动截取区域，或按下空格键后点按窗口，截取整个窗口。|
|`liveOverlay`|选择要实时翻译的区域或窗口。再次按下可重新选择。|
|`toggleLiveOverlay`|隐藏或恢复**上次所选区域**的实时翻译。隐藏时会停止截图和翻译。|
|`toggleLive`|保留当前译文，暂停或继续实时翻译。|
|`toggleLiveMode`|在“在原文上显示”和“独立窗口”之间切换。|

**截图窗口快捷键**仅在截图窗口处于活动状态时生效。下表列出了默认快捷键。

|键|操作|默认值|
| --- | --- | --- |
|`regionSave`|保存图片|`cmd - s`|
|`regionCopyImage`|复制图片|`cmd - c`|
|`regionCopyOriginal`|复制原文|`cmd - o`|
|`regionCopyTranslation`|复制译文|`cmd - t`|

```toml
[shortcuts]
selectRegion = "cmd + shift - c"
liveOverlay = "cmd + shift - o"
toggleLiveOverlay = "cmd + shift - k"
toggleLive = "cmd + shift - l"
toggleLiveMode = "cmd + shift - m"
```

> **从 2.6.0 开始**，`toggleOverlay` 已更名为 `liveOverlay`。旧的 `toggleOverlay` 不再生效，请在 `liveOverlay` 下重新指定快捷键。

<a id="translation"></a>
## `[translation]`

|键|类型|默认值|说明|
| --- | --- | --- | --- |
|`strategy`|string|`"lowLatency"`|`lowLatency` 对应“快速”，`highFidelity` 对应“高质量”。“高质量”需要 macOS 26.4 或更高版本，且 Apple Intelligence 已就绪。所选模型不可用时，SwiftyCrow 不会自动切换模式。|
|`keepOCRReady`|bool|`false`|SwiftyCrow 大约每 10 分钟及显示器唤醒时会识别一次内置示例文字，让你隔一段时间再翻译时少等一会儿。最近识别过文字、显示器休眠、低电量模式、温度过高或内存紧张时会跳过。此操作可能会增加耗电量，但不会截取屏幕。|

<a id="updates"></a>
## `[updates]`

|键|类型|默认值|说明|
| --- | --- | --- | --- |
|`automaticChecks`|bool|`true`|在后台定期检查新版本。|
|`checkInterval`|string|`"daily"`|将检查更新的频率设为 `hourly`、`daily` 或 `weekly`。|
