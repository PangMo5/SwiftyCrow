<!-- LANGUAGE-LINKS:START -->
[English](../LANGUAGE_MODELS.md) · [한국어](../ko/LANGUAGE_MODELS.md) · [日本語](../ja/LANGUAGE_MODELS.md) · [简体中文](../zh-Hans/LANGUAGE_MODELS.md) · [繁體中文](LANGUAGE_MODELS.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2026 Dmitry Karasev and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

<a id="installing-and-managing-translation-language-models"></a>
# 下載與管理翻譯語言

SwiftyCrow 會在 Mac 上辨識並翻譯文字。需要哪些模型，取決於你在「**設定**」→「**翻譯**」中選擇的翻譯模式。

<a id="quick-start"></a>
## 快速開始

如果看到「**無法翻譯**」，請先確認目前的翻譯模式。

1. 使用「**快速**」模式時，請打開 Mac 的「**系統設定**」。
2. 選擇「**一般**」→「**語言與地區**」。
3. 點按視窗下方的「**翻譯語言⋯**」。
4. 下載原文語言和翻譯語言，再回到 SwiftyCrow 試一次。

「**高品質**」模式需要 macOS 26.4 或以上版本。請確認已開啟 Apple Intelligence，且模型已準備就緒。

SwiftyCrow 不會自動切換模式。你可以在「**設定**」→「**翻譯**」中更改。

<a id="understanding-translation-models"></a>
## 認識翻譯模型

- **什麼是翻譯模型？** 這是 Mac 翻譯文字時使用的資料。「快速」模式使用另外下載的語言，「高品質」模式則使用隨 Apple Intelligence 安裝的模型。
- **需要網路連線嗎？** 下載模型時需要連上網路。準備好之後，文字辨識和翻譯都能離線完成。
- **需要多少儲存空間？** 下載大小依語言和模型而異。你可以在「系統設定」中移除不再使用的語言。
- **兩種語言都要下載嗎？** 使用「快速」模式時需要。例如，要將英文翻成中文，就要下載英文和中文。

<a id="step-by-step-installation"></a>
<a id="downloading-languages-for-low-latency"></a>
## 下載「快速」模式所需的語言

<a id="via-system-settings-recommended"></a>
### 從「系統設定」下載

1. 在「蘋果」選單中選擇「**系統設定**」。
2. 在側邊欄點按「**一般**」，再點按「**語言與地區**」。
3. 向下捲動，點按「**翻譯語言⋯**」。
4. 查看所需語言旁的按鈕或下載進度。
   - 如果顯示「**下載**」，表示尚未安裝該語言。
   - 如果顯示「**移除**」，表示已安裝該語言。若還會用到，請保留該語言。
   - 如果顯示進度列，表示正在下載。
5. 點按尚未安裝的語言旁的「**下載**」。
6. 等待兩種語言下載完成。
7. 回到 SwiftyCrow，試著翻譯一小段文字。

<a id="verify-installation"></a>
### 確認安裝

你可以在「**快速設定**」中確認目前的翻譯模式能否用於所選的語言組合。

1. 從選單列打開「**快速設定**」，前往「**準備翻譯**」步驟。
2. 選擇翻譯語言和要檢查的原文語言。
3. 點按「**重新檢查**」。在這裡選擇原文語言不會變更 App 的原文語言設定。

<a id="choosing-which-languages-to-install"></a>
## 選擇要安裝的語言

**通常只翻譯一種原文語言時**
- 下載畫面中常見的原文語言。例如，閱讀英文文件時要下載英文。
- 若要翻成中文，也要下載中文。

**使用「自動偵測」時**
- 即使同一畫面中有多種語言，SwiftyCrow 也會逐行偵測原文語言。
- 先下載翻譯語言和常見的原文語言。
- 其他語言可以等需要時再下載。

**語言組合範例**
- 英文 → 中文、日文、韓文、西班牙文、法文、德文
- 可用語言會因 macOS 版本和翻譯模式而異。

<a id="troubleshooting"></a>
## 疑難排解

<a id="unable-to-translate-error-appears"></a>
<a id="swiftycrow-says-translation-unavailable"></a>
### 出現「無法翻譯」時

請先閱讀標題下方的說明。可能是還沒下載所需語言、目前的模式不支援這個語言組合，或 Apple Intelligence 正在準備模型。

**解決方式**
1. 查看提示中的原文語言和翻譯語言。你也可以在 SwiftyCrow 的「**設定**」→「**語言**」中查看。
2. 使用「**快速**」模式時，點按「**開啟語言與地區設定**」→「**翻譯語言⋯**」，下載所需語言。
3. 使用「**高品質**」模式時，請在「系統設定」中確認已開啟 Apple Intelligence，等模型準備好後再試。

<a id="translation-works-for-some-languages-but-not-others"></a>
### 只有部分語言可以翻譯

各種翻譯模式支援的語言組合可能不同，也可能是還沒下載所需的模型。

**解決方式**
- 打開 SwiftyCrow 設定（`⌘,`），確認原文語言、翻譯語言和翻譯模式。
- 如果目前的模式不支援這個組合，請改用其他模式或語言。
- 如果「**自動偵測**」判斷的語言有誤，請手動選擇原文語言後再試。

<a id="translation-framework-unavailable"></a>
<a id="high-fidelity-is-unavailable"></a>
### 無法使用「高品質」模式時

SwiftyCrow 可在 macOS 26 或以上版本執行。「**高品質**」模式還需要支援 Apple Intelligence 的 Mac 和 macOS 26.4 或以上版本。

**確認 Mac 和 macOS 版本**
1. 在「蘋果」選單中選擇「**關於這台 Mac**」，確認 macOS 版本。
2. 在「系統設定」中確認已開啟 Apple Intelligence，且模型已準備就緒。
3. 如果無法使用 Apple Intelligence，請在 SwiftyCrow 中選擇「**快速**」模式並下載所需語言。

<a id="out-of-disk-space-after-installing-models"></a>
### 安裝模型後儲存空間不足

下載的語言會佔用 Mac 的儲存空間。你可以個別移除不再使用的語言。

**解決方式**
1. 打開「**系統設定**」→「**一般**」→「**語言與地區**」→「**翻譯語言⋯**」。
2. 點按不再需要的語言旁的「**移除**」。
3. 使用同一翻譯模型的其他 App 也可能需要重新下載該語言。
4. 日後需要時，可以從同一份列表重新下載。

<a id="slow-translation-or-low-latency-vs-high-fidelity"></a>
<a id="choosing-a-translation-mode-and-reducing-delays"></a>
### 選擇翻譯模式，縮短等候時間

在「**設定**」→「**翻譯**」中選擇「**翻譯模式**」。
- 預設的「**快速**」模式適合閱讀短訊息或經常變動的文字。
- 「**高品質**」模式使用 Apple Intelligence，譯文可能更自然，實際效果依原文而異。

> 在 **macOS 26.0 至 26.3** 上，「快速」模式使用 Apple 翻譯的預設模型。「高品質」模式需要 macOS 26.4 或以上版本，且 Apple Intelligence 已準備就緒。

如果缺少模型或不支援所選的語言組合，SwiftyCrow 會說明原因並保留你的選擇。你可以在設定中手動切換模式。

即使 Apple Intelligence 已準備就緒，使用「快速」模式仍要另外下載原文語言和翻譯語言。

**如果翻譯時間較長**
1. 在「**設定**」→「**翻譯**」中試試「**快速**」模式。
2. 如果隔一段時間再用時文字辨識較慢，可以在同一頁開啟「**讓文字辨識隨時就緒**」。SwiftyCrow 會定期辨識內建的範例文字，不會擷取螢幕，但可能會增加耗電量。
3. 如果頁面上的文字很多，可以只選取想讀的段落。文字較多時，兩種模式都可能需要幾秒鐘。

<a id="feedback"></a>
## 意見回饋

**如果還是無法下載模型或翻譯文字**
1. 到 [SwiftyCrow 的 GitHub Issues](https://github.com/PangMo5/SwiftyCrow/issues) 查看是否有人回報過類似問題。
2. 回報問題時，請提供 macOS 版本、翻譯模式、原文語言、翻譯語言和完整的錯誤訊息。
3. 也請說明下載是否已完成。請勿上傳含有個人資料的文字或截圖。

<a id="reading-difficult-sources"></a>
## 程式碼、漫畫等不易辨識的內容

辨識為程式碼或識別字的部分會保留畫面上的原貌。「**複製原文**」使用文字辨識結果，所以使用複製的程式碼前，請先核對名稱和符號。

若有多個詞可能辨識錯誤，或同一行混用不同文字而難以辨識，SwiftyCrow 會提醒你對照原文。App 不會自動更正拼字。文字太小、模糊、因影像壓縮而失真，或用語有歧義時，譯文仍可能出錯。

翻譯漫畫時，SwiftyCrow 會依照對話框的邊緣區分相鄰的台詞，並保留直排和旋轉文字的閱讀順序。遇到有圖案的背景時，App 會參考周圍的顏色和紋理來蓋住原文，因此無法完全還原被文字遮住的畫面。
