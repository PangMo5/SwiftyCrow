<!-- LANGUAGE-LINKS:START -->
[English](LANGUAGE_MODELS.md) · [한국어](ko/LANGUAGE_MODELS.md) · [日本語](ja/LANGUAGE_MODELS.md) · [简体中文](zh-Hans/LANGUAGE_MODELS.md) · [繁體中文](zh-Hant/LANGUAGE_MODELS.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2026 Dmitry Karasev and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

# Installing and Managing Translation Language Models

SwiftyCrow translates text on your Mac. Which models you need depends on the mode you choose in **Settings → Translation**.

## Quick Start

If you see **Translation unavailable**, check which mode you’re using.

1. For **Low latency**, open **System Settings** on your Mac.
2. Choose **General** → **Language & Region**.
3. Click **Translation Languages…** near the bottom of the window.
4. Download both the source and target languages, then try again in SwiftyCrow.

For **High fidelity**, check that Apple Intelligence is on and its model is ready. macOS 26.4 or later is required.

SwiftyCrow keeps the mode you chose. You can change it in **Settings → Translation**.

## Understanding Translation Models

- **What is a model?** It’s the data your Mac uses to translate text. Low latency uses downloaded languages. High fidelity uses models that come with Apple Intelligence.
- **Do I need an internet connection?** You’ll need one to download models. Once they’re ready, recognition and translation work offline.
- **How much storage do I need?** Download sizes vary by language and model. You can remove languages you no longer use in System Settings.
- **Do I need both languages?** For Low latency, yes. To translate English into Spanish, for example, download both English and Spanish.

<a id="step-by-step-installation"></a>
## Downloading languages for Low latency

### Via System Settings (Recommended)

1. Open the Apple menu and choose **System Settings**.
2. Click **General** in the sidebar, then **Language & Region**.
3. Scroll down and click **Translation Languages…**.
4. Check the status next to each language you need.
   - **Download** means the language isn’t installed yet.
   - **Remove** means the language is already installed. Leave it in place if you plan to use it.
   - A progress bar means the language is downloading.
5. Click **Download** for any missing languages.
6. Wait for both languages to finish downloading.
7. Return to SwiftyCrow and translate a short passage.

### Verify Installation

**Quick Setup** checks whether the selected translation mode is ready for a specific language pair.

1. From the menu bar, open **Quick Setup** and go to **Get ready**.
2. Choose a target language and the source language you want to check.
3. Click **Check again**. Choosing a source language here won’t change your usual source language setting.

## Choosing Which Languages to Install

**If you usually translate from one language**
- Download the language you read on screen, such as English.
- Download the language you want to translate into, such as Spanish.

**If you use Auto (detect)**
- SwiftyCrow identifies the source language of each line, even when several languages appear on the same screen.
- Download your target language and the source languages you use most often.
- You can add other languages as you need them.

**Examples of language pairs**
- English → Spanish, French, German, Chinese, Japanese
- Available languages vary with your macOS version and translation mode.

## Troubleshooting

<a id="unable-to-translate-error-appears"></a>
### SwiftyCrow says “Translation unavailable”

The message below the heading explains what to check. A missing download, an unsupported language pair, and an Apple Intelligence model that’s still loading each call for a different fix.

**What to try**
1. Check the source and target languages in the message or in **Settings → Languages**.
2. For **Low latency**, click **Open Language & Region…**, then **Translation Languages…**. Download any missing languages.
3. For **High fidelity**, check Apple Intelligence in System Settings. Wait for its model to finish downloading before trying again.

### Translation works for some languages but not others

The languages you can translate depend on the selected mode and which models are ready.

**What to try**
- Open SwiftyCrow Settings (`⌘,`) and check both languages and the translation mode.
- If the mode doesn’t support this pair, choose a different mode or language.
- If **Auto (detect)** picks the wrong language, set the source language yourself and try again.

<a id="translation-framework-unavailable"></a>
### High fidelity is unavailable

SwiftyCrow runs on macOS 26 or later. **High fidelity** also requires a Mac that supports Apple Intelligence and macOS 26.4 or later.

**Check your Mac and macOS version**
1. Choose **About This Mac** from the Apple menu and check your macOS version.
2. In System Settings, make sure Apple Intelligence is on and ready to use.
3. If you can’t use Apple Intelligence, select **Low latency** in SwiftyCrow and download the languages you need.

### Out of disk space after installing models

Downloaded languages take up space on your Mac. You can remove individual languages you no longer need.

**What to try**
1. Go to **System Settings → General → Language & Region → Translation Languages…**.
2. Click **Remove** next to a language you no longer need.
3. Removing the download also affects other apps that use the same on-device translation model.
4. If you need that language again, download it from the same list.

<a id="slow-translation-or-low-latency-vs-high-fidelity"></a>
### Choosing a translation mode and reducing delays

Choose a **Translation mode** in **Settings → Translation**.
- **Low latency** is the default. It works well for short messages and text that changes frequently.
- **High fidelity** uses Apple Intelligence. It can produce more natural phrasing, though the results vary by passage.

> On **macOS 26.0–26.3**, Low latency uses Apple Translation’s default model. High fidelity requires macOS 26.4 or later and a Mac with Apple Intelligence ready to use.

If a model is missing or a language pair isn’t supported, SwiftyCrow explains the problem and keeps your selection. You can change modes in Settings.

Even if Apple Intelligence is ready, you still need to download both languages separately for Low latency.

**If you have to wait for a translation**
1. Try **Low latency** in **Settings → Translation**.
2. If recognition takes longer after a break, try **Keep text recognition ready** in the same pane. SwiftyCrow periodically reads built-in sample text without capturing your screen. This can use more power.
3. For a page with lots of text, try selecting just the passage you need. Large captures can take several seconds in either mode.

## Feedback

**If you still can’t download a model or translate text**
1. Look for similar reports in [SwiftyCrow’s GitHub issues](https://github.com/PangMo5/SwiftyCrow/issues).
2. When reporting a problem, include your macOS version, translation mode, source and target languages, and the exact error message.
3. Mention whether the downloads had finished. Leave out any private text or screenshots.

## Reading difficult sources

SwiftyCrow leaves recognized code and identifiers as they appear on screen. **Copy original text** still uses text recognition, so double-check names and punctuation before using copied code.

If SwiftyCrow is unsure about several words or a line that mixes writing systems, it suggests comparing the translation with the original. It doesn’t correct spelling. Small, blurry, or compressed text and ambiguous terms can still lead to errors.

In comics, SwiftyCrow uses the edges of speech bubbles to separate nearby lines of dialogue. It keeps the reading order of vertical and rotated text. On patterned backgrounds, it uses nearby colors and textures to cover the original letters, so details hidden by the text can’t be restored exactly.
