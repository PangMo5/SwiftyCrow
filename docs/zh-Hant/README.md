<!-- LANGUAGE-LINKS:START -->
[English](../../README.md) · [한국어](../ko/README.md) · [日本語](../ja/README.md) · [简体中文](../zh-Hans/README.md) · [繁體中文](README.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

<a id="swiftycrow"></a>
# SwiftyCrow <img src="../../Resources/Marketing/app-icon.png" align="right" height="128" />

[![最新版本](https://img.shields.io/github/v/release/PangMo5/SwiftyCrow?sort=semver)](https://github.com/PangMo5/SwiftyCrow/releases/latest) [![下載](https://img.shields.io/github/downloads/PangMo5/SwiftyCrow/total)](https://github.com/PangMo5/SwiftyCrow/releases) ![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue) [![授權條款：AGPL-3.0-only](https://img.shields.io/badge/License-AGPL--3.0--only-blue.svg)](../../LICENSE)

直接在 Mac 上辨識和翻譯螢幕文字的 App。

選取螢幕上的範圍或視窗，就能翻譯其中的文字。使用擷取翻譯來儲存或複製結果，或開啟即時翻譯，閱讀不斷更新的內容。SwiftyCrow 直接在 Mac 上辨識和翻譯文字，不需要帳號或雲端 API。

<a id="see-swiftycrow-in-action"></a>
## SwiftyCrow 使用範例

[![觀看即時翻譯如何顯示碼頭變更公告](../../DemoLab/Edits/media/zh-Hant/tour.jpg)](https://swiftycrow.pangmo5.dev/zh-Hant/#demo-tour)

最後一班渡輪改在另一個碼頭登船。選取一次公告範圍，讀完更新後的公告，直接點按翻譯後的按鈕查看步行路線。下方影片還示範如何翻譯相機說明書、會議中共享的表格、影片字幕、遊戲對白和直排雜誌。

<a id="why-swiftycrow"></a>
## 什麼時候適合使用 SwiftyCrow？

圖片裡的文字、影片字幕或 App 中的部分內容，常常無法直接選取和複製。SwiftyCrow 直接讀取螢幕上的文字，讓你在原來的 App 裡就能閱讀譯文。

- **直接翻譯螢幕文字** 選取要翻譯的範圍即可，不必先儲存檔案或將文字複製到其他 App。
- **依需求選擇** 翻譯目前的畫面時用擷取翻譯。想閱讀不斷更新的內容，就用即時翻譯。
- **儲存與複製** 可以儲存或複製翻譯後的影像，也可以只複製原文或譯文。

<a id="features"></a>
## 主要功能

<a id="capture-and-reuse"></a>
### 擷取翻譯

<a href="https://swiftycrow.pangmo5.dev/zh-Hant/#demo-capture"><img align="right" src="../../DemoLab/Edits/media/zh-Hant/capture.jpg" width="160" alt="" /></a>

- **選取範圍或視窗** 拖移選取範圍。若要擷取整個視窗，請先按下**空白鍵**，再點按視窗。
- **在擷取畫面中閱讀** 擷取視窗會依原圖的版面顯示譯文。
- **縮放與配合視窗** 可以放大查看小字，也可以讓整張影像配合視窗大小。縮放比例為 100% 時，一個影像像素對應一個螢幕像素。
- **儲存與複製** 將翻譯後的影像儲存為 PNG，或複製影像、原文或譯文。即使放大或移動影像，儲存和複製的仍是原始解析度的完整影像。

<br clear="right" />

<a id="read-a-shared-screen"></a>
### 閱讀共享畫面上的表格

<a href="https://swiftycrow.pangmo5.dev/zh-Hant/#demo-work"><img align="right" src="../../DemoLab/Edits/media/zh-Hant/work.jpg" width="160" alt="" /></a>

- **擷取表格** 開會時，即使無法選取共享文件中的文字，也可以擷取表格。在同一列查看工作、負責團隊和進度。

<br clear="right" />

<a id="follow-changing-content"></a>
### 即時翻譯

<a href="https://swiftycrow.pangmo5.dev/zh-Hant/#demo-live"><img align="right" src="../../DemoLab/Edits/media/zh-Hant/live.jpg" width="160" alt="" /></a>

- **自動更新譯文** 只要選取一次範圍或視窗，新出現的文字也會自動翻譯。
- **繼續操作原來的 App** 在譯文上點按或捲動，仍然可以操作原來的 App。
- **暫停與繼續** 點按「**即時**」即可暫停或繼續翻譯。點按 **×** 即可關閉。
- **回到上次選取的範圍** 隱藏譯文後，擷取和翻譯都會停止。再次顯示時不必重新選取範圍。遇到相同文字時，SwiftyCrow 可以沿用先前的譯文。

<br clear="right" />

<a id="keep-the-original-in-view"></a>
#### 對照原文閱讀

<a href="https://swiftycrow.pangmo5.dev/zh-Hant/#demo-compare"><img align="right" src="../../DemoLab/Edits/media/zh-Hant/compare.jpg" width="160" alt="" /></a>

- **選擇顯示位置** 可以將譯文顯示在原文上，也可以在獨立視窗中閱讀。
- **在遊戲旁閱讀對白** 譯文會在獨立視窗中更新，不會擋住遊戲畫面。示範使用了在「設定」→「快速鍵」中自訂的快速鍵 ⌃⌥M。

<br clear="right" />

<a id="read-images-and-documents"></a>
### 閱讀圖片與文件

<a href="https://swiftycrow.pangmo5.dev/zh-Hant/#demo-layout"><img align="right" src="../../DemoLab/Edits/media/zh-Hant/layout.jpg" width="160" alt="" /></a>

- **閱讀順序：** 依閱讀順序辨識直排日文、中文和多欄文字。
- **頁面結構** 分辨標題、內文、圖片說明和側欄文字。
- **複製原文** 將雜誌中的段落貼到筆記。直排文字也會依照原來的閱讀順序複製。

<br clear="right" />

<a id="languages-and-translation"></a>
### 語言與翻譯

- **選擇語言** 從 macOS 支援的語言中選擇原文語言和翻譯語言，再下載所需的模型。若畫面中有多種語言，可將原文語言設為「**自動偵測**」，逐行辨識語言。
- **選擇翻譯模式** 想快點看到譯文，可以選擇「**快速**」。如果 Mac 使用 macOS 26.4 或以上版本且已啟用 Apple Intelligence，也可以選擇「**高品質**」，讓譯文更自然。

<a id="interface-and-settings"></a>
### 介面與設定

- **選單列** 從選單列啟動擷取翻譯或即時翻譯。你可以在設定中分別指定快速鍵。
- **啟動與更新** 可以設定是否在登入時啟動，並選擇自動檢查更新的頻率。
- **設定檔** 在 App 中更改的設定會儲存到 TOML 檔案。直接編輯檔案也會更新 App 中的設定。

<a id="install"></a>
## 安裝

需要 **macOS 26 或以上版本**。

**使用 Homebrew 安裝**（建議）

```sh
brew install --cask PangMo5/tap/swiftycrow
```

**直接下載** 從[發布頁面](https://github.com/PangMo5/SwiftyCrow/releases/latest)下載並打開最新的 `.dmg` 檔案，再將 SwiftyCrow 拖到「應用程式」檔案夾。每個版本都附有對應的原始碼下載連結。

第一次開啟 App 時，「快速設定」會引導你允許螢幕錄製、下載語言，並完成第一次擷取。開啟「系統設定」前，SwiftyCrow 會儲存目前進度和選取的語言。即使 App 重新啟動，也能接著設定。你可以在「設定」→「一般」→「權限」檢查螢幕錄製權限。

<a id="usage"></a>
## 使用方式

1. 開啟「設定」（`⌘,`）→「語言」，選擇**原文語言**與**翻譯語言**。
2. 在選單列選擇「**擷取翻譯**」或使用快速鍵。拖移選取文字，或按下**空白鍵**後點按視窗。拖移標題列可移動預覽視窗。按 `⌘+` 和 `⌘−` 縮放，點按百分比或按 `⌘0` 讓影像配合視窗大小。按 `⌘S` 儲存、`⌘C` 複製影像、`⌘O` 複製原文、`⌘T` 複製譯文、`Esc` 關閉。儲存或複製影像時，會保留完整畫面和原始解析度。
3. 點按「**即時翻譯**」，選取範圍或視窗。再點按一次即可重新選取。點按「**即時**」暫停或繼續翻譯，按 `⌘C` 複製全部譯文，點按 **×** 關閉。
4. 選取範圍後，即可使用「即時翻譯」旁的「**顯示譯文**」開關。關閉後會停止擷取和翻譯，再次開啟時會在同一範圍繼續翻譯。

初次安裝後，按 ⇧⌘1 啟動擷取翻譯，按 ⇧⌘2 選取即時翻譯範圍。可以在「快速設定」中更改這兩組快速鍵。若要更改儲存、複製等其他快速鍵，請前往「設定」→「快速鍵」。

<a id="troubleshooting"></a>
## 疑難排解

<a id="unable-to-translate-or-a-missing-model-hint"></a>
### 翻譯失敗或提示缺少模型

如果看到「**無法翻譯**」，請查看詳細資訊。選擇「**快速**」時，確認是否已下載所需語言。選擇「**高品質**」時，確認 Apple Intelligence 是否已就緒。

**下載「快速」模式所需的語言**

1. 開啟**系統設定** → **一般** → **語言與地區**。
2. 向下捲動，選擇「**翻譯語言⋯**」。
3. 點按原文語言與翻譯語言旁邊的「**下載**」。使用「**自動偵測**」時，請下載螢幕上可能出現的所有原文語言。
4. 重新啟動 SwiftyCrow 後再試。

在擷取視窗或選單列查看錯誤訊息。即時翻譯時，點按警告圖像即可查看詳細內容。點按「**開啟語言與地區設定**」可以在 Mac 的「翻譯語言」中下載所需語言或移除不再使用的語言。點按「**開啟設定**」則可更改 SwiftyCrow 的翻譯模式。

詳細資訊請參閱 [docs/LANGUAGE_MODELS.md](LANGUAGE_MODELS.md)。

<a id="configuration"></a>
## 設定

設定儲存在 `~/.config/SwiftyCrow/config.toml` 中。`[languages]`、`[overlay]`、`[shortcuts]`、`[translation]` 和 `[updates]` 這幾個資料表對應 App 中的設定項目。不論在 App 中更改設定或直接編輯檔案，變更都會同步到另一邊。

如需完整的設定項目、預設值和快速鍵寫法，請參閱[設定指南](CONFIGURATION.md)。

<a id="development"></a>
## 開發

<a id="requirements"></a>
### 環境需求

- 包含 Swift 6.4.2 與 macOS 27.2 SDK 的 Xcode 27.2
- [mise](https://mise.jdx.dev)（透過 `.mise.toml` 管理 SwiftFormat 與建置工作）
- 用於版本控制的 [Jujutsu](https://docs.jj-vcs.dev)（`jj`）

<a id="building-from-source"></a>
### 從原始碼建置

```sh
export SWIFTYCROW_DEVELOPMENT_IDENTITY="Apple Development: YOUR_NAME (CERTIFICATE_ID)"
mise install               # installs the pinned SwiftFormat version
mise run generate          # resolves SPM dependencies
mise run build             # builds and signs the Debug app
mise run test              # runs the app tests through SwiftPM
open Package.swift         # opens the package in Xcode
```

專案使用 `.xcode-version` 指定的 Xcode 27.2。mise 只為這個專案設定 `DEVELOPER_DIR`，不會更改系統預設的 Xcode。若 shell 未自動啟用 mise，請使用 `mise exec -- swift ...`。建置時使用所選 Xcode 隨附的 SDK，App 最低支援 macOS 26.0。

執行 `mise run format` 套用 Airbnb 樣式，執行 `mise run format:check` 進行檢查。上游設定的修訂版本記錄於 `.swiftformat`。

<a id="version-control"></a>
### 版本控制

在同一個工作目錄中搭配使用 Git 和 `jj`，保留既有的 Git 歷程與 GitHub 遠端儲存庫設定。複製儲存庫後，先執行一次 `jj git init --colocate`，再執行 `jj bookmark track main@origin`。用 `jj status` 和 `jj diff` 查看變更，用 `jj new -m "description"` 開始新工作。工作書籤的名稱以 `pangmo5/` 開頭。用 `jj git fetch` 取得遠端更新。

Debug 版本使用 Apple Development 憑證簽署。將 `SWIFTYCROW_DEVELOPMENT_IDENTITY` 設為憑證名稱或指紋。為 Debug 版本使用獨立的套件識別碼，並維持相同的簽署身分，有助於在重新建置後保留螢幕錄製權限。請將設定儲存到 shell 設定檔或本機的 `.mise.local.toml` 檔案。

```toml
[env]
SWIFTYCROW_DEVELOPMENT_IDENTITY = "Apple Development: YOUR_NAME (CERTIFICATE_ID)"
# Optional when several distribution certificates are installed:
# SWIFTYCROW_DISTRIBUTION_IDENTITY = "Developer ID Application: YOUR_NAME (TEAM_ID)"
```

`App/Info.plist` 中的公開金鑰用來驗證官方更新。若你維護自己的分支版本，請使用獨立的更新來源，並在封裝 App 時將 `SWIFTYCROW_SPARKLE_PUBLIC_ED_KEY` 設為對應的公開金鑰。簽署用的私密金鑰應存放在儲存庫之外。

App 和網站都從 `VERSION` 讀取版本號。執行 `mise run build release` 可建置支援 arm64 和 x86_64、以 Developer ID 簽署的通用 App。Debug 版本輸出到 `DerivedData/Build/Products/Debug`，Release 版本輸出到 `DerivedData/Build/Products/Release`。

<a id="localization-and-site-previews"></a>
### 在地化與網站預覽

用語和寫作風格請參閱 [docs/LOCALIZATION.md](../LOCALIZATION.md)。App、文件和網站支援相同的五種語言。每次建置 App 時都會核對產生的檔案是否與翻譯資源一致。

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/Site
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/Site --port 8085
```

<a id="tech-stack"></a>
### 技術組成

- 使用 **Swift Package Manager** 管理 App 模組、相依項目和測試。使用 Apple 工具封裝和簽署 App，不需要 Xcode 專案。
- 使用 **TCA**（`swift-composable-architecture`）管理 App 與擷取狀態，透過 `@DependencyClient` 注入相依項目。
- 使用 **swift-sharing** 的 `fileStorage` 儲存設定，並使用 **swift-toml** 讀寫 TOML 檔案。
- 使用 **Magnet** 註冊全域快速鍵，透過自訂輸入欄位設定按鍵組合。
- App 內更新使用 **Sparkle**。
- 使用 **Apple Vision** 辨識文字、**Apple 翻譯**進行翻譯、**ScreenCaptureKit** 擷取螢幕。
- 使用 `.swiftformat` 中的 [Airbnb SwiftFormat](https://github.com/airbnb/swift) 設定統一原始碼格式。

<a id="support-development"></a>
## 贊助開發

如果 SwiftyCrow 對你有幫助，歡迎請我喝杯咖啡，支持後續開發。

<a href="https://buymeacoffee.com/pangmo5"><img src="https://pangmo5.dev/buy-me-a-coffee.png" alt="Buy Me a Coffee" width="144"></a>

<a id="license"></a>
## 授權條款

[GNU Affero General Public License v3.0 only](../../LICENSE) (`AGPL-3.0-only`). Copyright (C) 2021-2026 PangMo5.

散布修改後的版本時，必須以相同授權條款提供對應的原始碼。第 13 條也要求透過網路使用的修改版向遠端使用者提供對應原始碼。

這份 README 與 `docs/LANGUAGE_MODELS.md` 包含先前以 MPL-2.0 提交的文件貢獻，依檔案中的說明，仍可選擇 [MPL-2.0](https://www.mozilla.org/MPL/2.0/) 或 AGPL-3.0-only 使用。專案於 2021 年採用 MIT 授權條款，2026 年先改為 MPL-2.0，再改為 AGPL-3.0-only。

使用的套件授權條款與確切原始碼修訂記錄在 [THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md) 中。此檔案與授權條款均包含在發布的 App 套件內。
