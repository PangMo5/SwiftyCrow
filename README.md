<!-- LANGUAGE-LINKS:START -->
[English](README.md) · [한국어](docs/ko/README.md) · [日本語](docs/ja/README.md) · [简体中文](docs/zh-Hans/README.md) · [繁體中文](docs/zh-Hant/README.md)
<!-- LANGUAGE-LINKS:END -->

<!--
SPDX-FileCopyrightText: 2021-2026 PangMo5 and contributors
SPDX-License-Identifier: MPL-2.0 OR AGPL-3.0-only
-->

# SwiftyCrow <img src="Resources/Marketing/app-icon.png" align="right" height="128" />

[![Latest release](https://img.shields.io/github/v/release/PangMo5/SwiftyCrow?sort=semver)](https://github.com/PangMo5/SwiftyCrow/releases/latest)
[![Download](https://img.shields.io/github/downloads/PangMo5/SwiftyCrow/total)](https://github.com/PangMo5/SwiftyCrow/releases)
![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue)
[![License: AGPL-3.0-only](https://img.shields.io/badge/License-AGPL--3.0--only-blue.svg)](LICENSE)

A screen translator that runs entirely on your Mac.

Select an area or window to translate the text on your screen. Capture it once to save or copy the result, or use live translation to read new text as it appears. SwiftyCrow recognizes and translates text on your Mac. You don’t need an account or a cloud API.

## See SwiftyCrow in action

[![Watch live translation update when a ferry changes piers](DemoLab/Edits/media/en/tour.jpg)](https://swiftycrow.pangmo5.dev/#demo-tour)

The last ferry has changed piers. Select the notice once, read the update and click the translated button to see the walking route. The demos below show a camera manual, a shared project table, video subtitles, game dialogue and a magazine with vertical text.

## Why SwiftyCrow?

Some text is hard to select, especially in images, videos, and app windows. SwiftyCrow reads it directly from the screen so you can keep using the app you’re in.

- **Translate on screen.** Select an area without saving a file or copying text into another app.
- **Choose how to read.** Capture a page once, or turn on live translation for changing text.
- **Save or copy the result.** Keep the translated image or copy just the original text or translation.

## Features

### Capture and reuse

<a href="https://swiftycrow.pangmo5.dev/#demo-capture"><img align="right" src="DemoLab/Edits/media/en/capture.jpg" width="160" alt="" /></a>

- **Select an area or a window.** Drag to select an area, or press **Space** and click a window to capture it.
- **Read the translated image.** The capture window shows the translation in the original layout.
- **Zoom and fit.** Zoom in to read small text or fit the image to the window. At 100%, one image pixel matches one display pixel.
- **Save and copy.** Save a PNG, copy the translated image, or copy the original text or translation. Even when zoomed in, you get the whole image at its original resolution.

<br clear="right" />

### Read a shared screen

<a href="https://swiftycrow.pangmo5.dev/#demo-work"><img align="right" src="DemoLab/Edits/media/en/work.jpg" width="160" alt="" /></a>

- **Capture the table.** In a meeting, select the shared document even if you can’t select its text. Check each task, team and status in the same row.

<br clear="right" />

### Follow changing content

<a href="https://swiftycrow.pangmo5.dev/#demo-live"><img align="right" src="DemoLab/Edits/media/en/live.jpg" width="160" alt="" /></a>

- **Translate changing text.** Select an area or window once. SwiftyCrow automatically translates new text there.
- **Keep using the original app.** Click or scroll right through the translated text.
- **Pause and resume.** Click **LIVE** to pause or resume translation. Click **×** to close it.
- **Return to the same area.** Hide the translation to stop capture and translation. Show it again to resume without reselecting the area. SwiftyCrow can reuse translations for text you’ve already seen.

<br clear="right" />

#### Keep the original in view

<a href="https://swiftycrow.pangmo5.dev/#demo-compare"><img align="right" src="DemoLab/Edits/media/en/compare.jpg" width="160" alt="" /></a>

- **Choose where to read.** Show the translation over the original text or in a separate window.
- **Read game dialogue side by side.** Keep the game visible while the translation updates in a separate window. The demo uses a custom shortcut (⌃⌥M) set in Settings → Shortcuts.

<br clear="right" />

### Read images and documents

<a href="https://swiftycrow.pangmo5.dev/#demo-layout"><img align="right" src="DemoLab/Edits/media/en/layout.jpg" width="160" alt="" /></a>

- **Reading order.** SwiftyCrow reads vertical Japanese and Chinese text and multi-column pages in sequence.
- **Page structure.** SwiftyCrow distinguishes headings, paragraphs, captions, and sidebars.
- **Copy the original.** Paste a passage from the magazine into your notes. Vertical columns are copied in their original reading order.

<br clear="right" />

### Languages and translation

- **Choose your languages** in Settings and download the models you need. If a screen contains more than one language, choose **Auto (detect)** to identify the source language of each line.
- **Choose a translation mode.** Use **Low latency** for speed. On a Mac with macOS 26.4 or later and Apple Intelligence enabled, you can also choose **High fidelity** for more natural phrasing.

### Interface and settings

- **Start translating from the menu bar.** Choose Capture translation or Live translation. Set shortcuts for either in Settings.
- **Launch at login** and choose how often SwiftyCrow checks for updates.
- **Edit settings** in the app or in the TOML file. Changes appear in both places.

## Install

Requires **macOS 26+**.

**Install with Homebrew** (recommended)

```sh
brew install --cask PangMo5/tap/swiftycrow
```

**Download the latest `.dmg`** from the [Releases page](https://github.com/PangMo5/SwiftyCrow/releases/latest). Open it and drag SwiftyCrow to Applications. Each release also links to its source code.

On first launch, Quick Setup helps you allow screen recording, download languages, and try your first capture. If macOS restarts the app while you’re in System Settings, you can pick up where you left off with the same language selected. Check screen recording access anytime in Settings → General → Permissions.

## Usage

1. Open Settings (`⌘,`) → Languages and choose the **Source language** and **Target language**.
2. Choose **Capture translation** from the menu bar or use its shortcut. Drag to select text, or press **Space** and click a window. Drag the title bar to move the preview. Zoom with `⌘+` and `⌘−`. Click the percentage or press `⌘0` to fit the image. Use `⌘S` to save, `⌘C` to copy the image, `⌘O` to copy the original text, `⌘T` to copy the translation, and `Esc` to close. Saving or copying the image always includes the full capture at its original resolution.
3. Choose **Live translation** and select an area or window. Click the same button to change the selection. Click **LIVE** to pause or resume, press `⌘C` to copy the full translation, or click **×** to close.
4. Once you’ve selected an area, use the **Show translation** switch next to Live translation. Turn it off to stop capture and translation. Turn it back on to resume in the same area.

On a new installation, press ⇧⌘1 to capture or ⇧⌘2 to select an area for live translation. Customize these shortcuts in Quick Setup. To change any shortcut, including save and copy, open Settings → Shortcuts.

## Troubleshooting

### "Unable to translate" or a missing-model hint

If you see **Translation unavailable**, check the details. For **Low latency**, you may need to download one or both languages. For **High fidelity**, check that Apple Intelligence is ready.

**Download languages for Low latency**

1. Open **System Settings** → **General** → **Language & Region**
2. Scroll down and choose **Translation Languages…**.
3. Click **Download** for both languages. With **Auto (detect)**, download each language you expect to see.
4. Reopen SwiftyCrow and try translating again.

Look for the error message in the capture window or menu bar. During live translation, click the warning icon. **Open Language & Region…** takes you to System Settings to manage downloaded languages. **Open Settings** takes you to SwiftyCrow’s translation settings to change modes. You can remove unused downloads in **Translation Languages…**.

For more details, see [docs/LANGUAGE_MODELS.md](docs/LANGUAGE_MODELS.md).

## Configuration

SwiftyCrow saves settings in `~/.config/SwiftyCrow/config.toml`. The `[languages]`, `[overlay]`,
`[shortcuts]`, `[translation]`, and `[updates]` tables correspond to the settings in the app.
Changes you make in either place appear in the other.

See the [configuration guide](docs/CONFIGURATION.md) for the full list of keys, default values, and
shortcut syntax.

## Development

### Requirements

- Xcode 27.2 with Swift 6.4.2 and the macOS 27.2 SDK
- [mise](https://mise.jdx.dev) (manages SwiftFormat and build tasks via `.mise.toml`)
- [Jujutsu](https://docs.jj-vcs.dev) (`jj`) for version control

### Building from source

```sh
export SWIFTYCROW_DEVELOPMENT_IDENTITY="Apple Development: YOUR_NAME (CERTIFICATE_ID)"
mise install               # installs the pinned SwiftFormat version
mise run generate          # resolves SPM dependencies
mise run build             # builds and signs the Debug app
mise run test              # runs the app tests through SwiftPM
open Package.swift         # opens the package in Xcode
```

The project uses Xcode 27.2 as specified in `.xcode-version`. mise sets `DEVELOPER_DIR` for this
project without changing the system-wide Xcode selection. If your shell doesn’t load mise
automatically, use `mise exec -- swift ...`. The SDK comes from the selected Xcode. The minimum
deployment target is macOS 26.0.

Run `mise run format` to apply the Airbnb style and `mise run format:check`
to check it. The upstream configuration revision is recorded in `.swiftformat`.

### Version control

Use `jj` alongside Git in the same working directory. This preserves Git history and GitHub remotes.
In a fresh clone, run `jj git init --colocate` once, then `jj bookmark track main@origin`. Review
changes with `jj status` and `jj diff`, and start a task with `jj new -m "description"`. Prefix task
bookmarks with `pangmo5/`. Run `jj git fetch` to fetch updates.

Sign Debug builds with an Apple Development certificate. Set `SWIFTYCROW_DEVELOPMENT_IDENTITY` to
the certificate name or fingerprint. Using a consistent signing identity and a separate Debug bundle
ID helps preserve screen recording access across builds. Save your settings in your shell profile or
a local `.mise.local.toml` file.

```toml
[env]
SWIFTYCROW_DEVELOPMENT_IDENTITY = "Apple Development: YOUR_NAME (CERTIFICATE_ID)"
# Optional when several distribution certificates are installed:
# SWIFTYCROW_DISTRIBUTION_IDENTITY = "Developer ID Application: YOUR_NAME (TEAM_ID)"
```

The public key in `App/Info.plist` verifies updates from the official feed. If you maintain a fork,
use your own feed and set `SWIFTYCROW_SPARKLE_PUBLIC_ED_KEY` to its public key when packaging the
app. Keep private signing keys outside the repository.

The app and website both read their version from `VERSION`. Run `mise run build release` to build a
universal app for arm64 and x86_64 signed with Developer ID. Debug builds go to
`DerivedData/Build/Products/Debug` and Release builds to `DerivedData/Build/Products/Release`.

### Localization and site previews

Use [docs/LOCALIZATION.md](docs/LOCALIZATION.md) for terminology and style. The app, documentation, and website support the same five languages. Each app build checks the generated files against the string catalogs.

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/Site
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/Site --port 8085
```

### Tech stack

- **Swift Package Manager** manages the app module, dependencies, and tests. Apple’s tools package and sign the app without an Xcode project.
- **TCA** (`swift-composable-architecture`) manages app and capture state. Dependencies use `@DependencyClient`.
- **swift-sharing** persists settings with `fileStorage` and uses **swift-toml** to read and write TOML.
- **Magnet** registers global shortcuts. A custom control lets you set the key combinations.
- **Sparkle** for in-app updates
- **Apple Vision** for OCR, **Apple Translation** for translation, **ScreenCaptureKit** for capture
- Source style enforced by the [Airbnb SwiftFormat](https://github.com/airbnb/swift) configuration in `.swiftformat`

## Support development

If you find SwiftyCrow useful, you can support its development with a coffee.

<a href="https://buymeacoffee.com/pangmo5"><img src="https://pangmo5.dev/buy-me-a-coffee.png" alt="Buy Me a Coffee" width="144"></a>

## License

[GNU Affero General Public License v3.0 only](LICENSE) (`AGPL-3.0-only`). Copyright (C) 2021-2026 PangMo5.

If you distribute a modified version, you must make its corresponding source available under the same license. Section 13 also requires modified versions used over a network to offer their corresponding source to remote users.

This README and `docs/LANGUAGE_MODELS.md` contain earlier documentation contributions made under MPL-2.0 and remain available under either [MPL-2.0](https://www.mozilla.org/MPL/2.0/) or AGPL-3.0-only, as indicated in those files. The project was originally MIT-licensed in 2021 and moved to MPL-2.0, then AGPL-3.0-only, in 2026.

Licenses and exact source revisions for incorporated packages are recorded in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Both that file and this license are included in the distributed app bundle.
