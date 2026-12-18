<!-- LANGUAGE-LINKS:START -->
[English](../CONFIGURATION.md) · [한국어](../ko/CONFIGURATION.md) · [日本語](../ja/CONFIGURATION.md) · [简体中文](../zh-Hans/CONFIGURATION.md) · [繁體中文](CONFIGURATION.md)
<!-- LANGUAGE-LINKS:END -->

<a id="configuration"></a>
# 設定

這份指南以 `main` 分支為準。若要查看已發布版本的設定，請從[版本標籤清單](https://github.com/PangMo5/SwiftyCrow/tags)選擇對應版本，再開啟這份檔案。

SwiftyCrow 預設將設定儲存在以下檔案中。

```
~/.config/SwiftyCrow/config.toml
```

如果已設定環境變數 `$XDG_CONFIG_HOME`，設定檔就位於 `$XDG_CONFIG_HOME/SwiftyCrow/config.toml`。SwiftyCrow 會在初次啟動時建立檔案，並在你更改設定時自動儲存。App 執行期間，直接編輯檔案也會套用變更。

設定檔會依 App 中的設定項目分成以下幾個資料表。

- **`[capture]`** 擷取區域的時機
- **`[languages]`** 原文語言和翻譯語言
- **`[overlay]`** 即時翻譯的顯示方式
- **`[shortcuts]`** 全域快速鍵與擷取視窗快速鍵
- **`[translation]`** 翻譯模式與文字辨識
- **`[updates]`** 自動檢查更新

上次選取的翻譯範圍會另行儲存。

- 範圍的位置和大小儲存在 `~/Library/Application Support/SwiftyCrow/overlay-frame.json` 中。

<a id="shortcut-syntax"></a>
## 快速鍵語法

快速鍵使用 skhd 格式。用 `+` 連接修飾鍵，再輸入 ` - ` 和主要按鍵。沒有修飾鍵時，只需填入按鍵名稱。

```
cmd + shift - c
ctrl + alt - space
cmd + ctrl + shift + alt - z
```

可用的修飾鍵包括 `cmd`、`ctrl`、`alt`（Option）和 `shift`。主要按鍵可以是英文字母、數字、`tab`、`return`、`space`、方向鍵（`left`、`right`、`up`、`down`）或標點符號等。若要清除快速鍵，請將值設為空字串。

即時翻譯會依畫面變化自動調整擷取頻率。畫面靜止時會降低頻率，沿用未變更內容的辨識結果。停止捲動後會立即重新檢查。舊設定 `[capture].interval` 不再生效，下次儲存時會移除。

<a id="capture"></a>
## `[capture]`

|鍵|類型|預設值|說明|
| --- | --- | --- | --- |
|`freezeBeforeSelection`|bool|`false`|預設會在拖移結束時擷取所選區域。在「設定」→「一般」中開啟**選取區域時凍結螢幕**，就會在選取區域前擷取所有顯示器的畫面。即使選單或彈出式視窗關閉，仍能選取其中的內容。選取視窗和即時翻譯仍會使用目前的畫面。|

<a id="languages"></a>
## `[languages]`

原文語言和翻譯語言各有一個資料表。請在 `code` 填入 BCP 47 語言標籤。原文語言也能使用自動偵測。Mac 必須支援這兩種語言的翻譯，原文語言還需要支援文字辨識。請下載所選翻譯模式需要的模型。

```toml
[languages.source]
code = "auto"

[languages.target]
code = "ko-KR"
```

|鍵|類型|預設值|說明|
| --- | --- | --- | --- |
|`source.code`|string|`"auto"`|設定**原文語言**。預設值 `"auto"` 表示逐行偵測語言。若要固定語言，請填入語言代碼，例如 `"en-US"`。|
|`target.code`|string|系統語言|設定譯文使用的**翻譯語言**，預設為 Mac 的偏好語言。|

<a id="overlay"></a>
## `[overlay]`

在選單列點按「**即時翻譯**」或使用 `liveOverlay` 快速鍵，選取範圍或視窗。再點按一次即可重新選取。點按譯文時可以操作原來的 App。點按控制按鈕、可調整大小的邊緣或已開啟的提示視窗時，則會操作 SwiftyCrow。點按「**即時**」暫停或繼續翻譯，點按 **×** 關閉。

選取範圍後，可用 `toggleLiveOverlay` 快速鍵或「**顯示譯文**」開關隱藏或顯示譯文。隱藏時會停止擷取和翻譯，再次顯示時會在同一範圍繼續。選取範圍前，開關和快速鍵都無法使用。

|鍵|類型|預設值|說明|
| --- | --- | --- | --- |
|`hideOnHover`|bool|`false`|將游標移到譯文上時，暫時隱藏譯文，方便查看原文。|
|`liveMode`|string|`"inPlace"`|設為 `inPlace` 時，譯文會顯示在原文上。設為 `window` 時，原文上只會留下一圈細框標示選取範圍，譯文則顯示在獨立視窗中。|

<a id="shortcuts"></a>
## `[shortcuts]`

請使用上方的 skhd 格式填寫快速鍵。省略對應的設定項目時，擷取翻譯預設使用 ⇧⌘1，選取即時翻譯範圍預設使用 ⇧⌘2。自訂的快速鍵會保留。將值設為空字串即可清除快速鍵，包括預設快速鍵。

使用其他 App 時也能使用**全域快速鍵**。

|鍵|操作|
| --- | --- |
|`selectRegion`|拖移擷取範圍，或按下空白鍵後點按視窗，擷取整個視窗。|
|`liveOverlay`|選取要即時翻譯的範圍或視窗。再按一次可重新選取。|
|`toggleLiveOverlay`|隱藏或繼續翻譯**上次選取的範圍**。隱藏時會停止擷取和翻譯。|
|`toggleLive`|保留目前的譯文，暫停或繼續即時翻譯。|
|`toggleLiveMode`|在「顯示在原文上」和「獨立視窗」之間切換。|

**擷取視窗快速鍵**只在使用擷取視窗時有效。下表列出預設快速鍵。

|鍵|操作|預設值|
| --- | --- | --- |
|`regionSave`|儲存影像|`cmd - s`|
|`regionCopyImage`|複製影像|`cmd - c`|
|`regionCopyOriginal`|複製原文|`cmd - o`|
|`regionCopyTranslation`|複製譯文|`cmd - t`|

```toml
[shortcuts]
selectRegion = "cmd + shift - c"
liveOverlay = "cmd + shift - o"
toggleLiveOverlay = "cmd + shift - k"
toggleLive = "cmd + shift - l"
toggleLiveMode = "cmd + shift - m"
```

> **從 2.6.0 起**，`toggleOverlay` 已更名為 `liveOverlay`。舊的 `toggleOverlay` 不再生效，請在 `liveOverlay` 重新指定快速鍵。

<a id="translation"></a>
## `[translation]`

|鍵|類型|預設值|說明|
| --- | --- | --- | --- |
|`strategy`|string|`"lowLatency"`|`lowLatency` 對應「快速」，`highFidelity` 對應「高品質」。「高品質」需要 macOS 26.4 或以上版本，且 Apple Intelligence 已準備就緒。若無法使用所選模型，SwiftyCrow 不會自動切換模式。|
|`keepOCRReady`|bool|`false`|SwiftyCrow 約每 10 分鐘及顯示器喚醒時會辨識一次內建範例文字，讓你隔一段時間再翻譯時能少等一會兒。最近辨識過文字、顯示器睡眠、低耗電模式、溫度過高或記憶體不足時會略過。這項操作可能會增加耗電量，但不會擷取螢幕。|

<a id="updates"></a>
## `[updates]`

|鍵|類型|預設值|說明|
| --- | --- | --- | --- |
|`automaticChecks`|bool|`true`|在背景定期檢查新版本。|
|`checkInterval`|string|`"daily"`|將檢查更新的頻率設為 `hourly`、`daily` 或 `weekly`。|
