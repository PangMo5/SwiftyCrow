<!-- LANGUAGE-LINKS:START -->
[English](CHANGELOG.md) · [한국어](docs/ko/CHANGELOG.md) · [日本語](docs/ja/CHANGELOG.md) · [简体中文](docs/zh-Hans/CHANGELOG.md) · [繁體中文](docs/zh-Hant/CHANGELOG.md)
<!-- LANGUAGE-LINKS:END -->

# Changelog

All notable changes to SwiftyCrow. This file is the source of truth for the
release notes shown on the website and on GitHub Releases (the release workflow
appends an Install / Update section when publishing).

## 2.12.0 (2026-12-18)

### Capture menus and popovers

- Turn on **Freeze screen during area selection** in Settings → General. SwiftyCrow takes a snapshot of each display before you select an area, so you can drag over a menu or search results even after they disappear.
- The option is off by default. With it off, SwiftyCrow captures the area when you finish dragging. Window selection and live translation always use the current screen.

## 2.11.0 (2026-12-16)

### Capture and live translation

- **Read crowded pages.** Menu items, badges and chart labels stay separate from nearby text. Sentences that wrap across lines in articles and speech bubbles are translated together. Equations, footnotes and icons keep their place.
- **Follow changing tables.** SwiftyCrow uses column headings to translate repeated values consistently. Text size and position stay steadier as you scroll, switch themes or receive new data.
- **Smoother updates.** Captures and live translation reuse unchanged parts of the image and share identical translation requests. SwiftyCrow checks for missing lines without adding duplicates between rows.
- Fixed the order of copied text when a vertical passage is recognized as separate columns. The original and its translation now follow the reading order of the source.
- Fixed a crash that could occur when restoring the background behind translated text.

### Text recognition and setup

- **Less waiting after a break.** Turn on **Keep text recognition ready** in Settings → Translation to let SwiftyCrow periodically read built-in sample text. This can shorten the wait before your next capture. It never captures your screen for this task. The option is off by default and may use more power.
- **Help for your translation mode.** Quick Setup checks language downloads for Low latency and Apple Intelligence availability for High fidelity. If a model is unavailable, the app explains what to check and helps you open the relevant settings.

### Language and documentation updates

- Replaced the website demos in all five languages. See a ferry notice change, copy an illustrated manual, read a shared table, follow video subtitles, solve a puzzle and save a passage written vertically.
- Revised app labels, help, demo captions and the website in all five languages. Live translation now reports empty or incomplete results in your app language.
- Added an optional link to support development in **Settings → About** and on the website.

## 2.10.1 (2026-10-06)

### Fixes

- **Translations stay in their source regions:** Keep menu items and labels in their individual original text areas. Improve paragraph alignment, font fitting, links, emphasis, and inline backgrounds without rearranging the surrounding interface.
- **Preserve code and interface symbols:** Retain the original pixels of recognized code, file names, technical literals, and controls instead of translating or retyping them. Improve footnote attachment to translated text and ruby placement.
- **Recover more difficult text:** Improve detection of missed line edges, vertical columns, mixed-language paragraphs, and Japanese ruby. Reduce accidental erasure of artwork and controls when replacing source text.
- **Clearer errors and warning details:** Capture results and the menu bar provide the same recovery actions. Click the live overlay warning to read its message and open Settings; the duplicate lower error banner is removed. Incomplete translation responses now report an error instead of appearing complete.
- **Capture the source before showing the result:** Acquire the screenshot before presenting the result window, preventing its loading interface from racing the capture. Closing or replacing a result cancels its pending work. Fix a crash when closing the result window.
- **Safer live updates:** Prevent stale translations and source masks from being applied to a changed frame, and discard results from a replaced or closed capture.

### Changed

- SwiftyCrow now uses only the translation mode selected in Settings. If its model is missing or unavailable, install the required languages or choose another mode yourself. Existing language and shortcut settings are retained; High Fidelity requires macOS 26.4 or later and ready Apple Intelligence.

### Known limitations

- OCR and translation can still misread difficult comic text or choose the wrong meaning. Compare uncertain results with the original; copied source text comes from OCR even when the original pixels are preserved.

## 2.10.0 (2026-09-17)

### Improvements

- **Translations follow the source layout:** Keep paragraph alignment and text styles close to the original. Text recognized as code or commands stays untranslated. Vertical text uses a writing direction appropriate for the translated language.
- **More reliable difficult captures:** Improve printed-dialogue boundaries, ruby handling, rotated text, and mixed-language recognition. Review indicators flag uncertain text.
- **Capture zoom and pan:** Move the capture window, then pinch, scroll, or drag to inspect the image. Click the zoom percentage to fit the whole capture. Save or copy the complete translated image at its original resolution.
- **Live translation:** Refresh from the current screen with adaptive capture timing, skip unchanged content, and cancel outdated work. Hide translation and resume in the remembered area and reading-window position; disconnected displays no longer leave that window offscreen.
- **Use available local models:** When the preferred model is missing, use an installed alternative and explain the choice. Click the live overlay's information button for details.
- **A clearer translation menu:** Start capture or live translation directly, see the selected languages, and reveal live controls only while an overlay is active.
- **Quick Setup and What's New:** New users can prepare screen access, language downloads, and shortcuts before their first capture. Existing users can see the main changes after a feature release. Both guides are available from the menu bar.
- **Default shortcuts:** Start a capture with ⇧⌘1 and select a live translation area with ⇧⌘2. Customize them in Quick Setup or Settings. Existing custom bindings remain unchanged.
- **Five interface languages:** Use the app, guides, and website in English, Korean, Japanese, Simplified Chinese, and Traditional Chinese for Taiwan.

### Fixes

- **Crisp region captures:** Dragged selections align to display pixels, avoiding an extra resampled row or column before text recognition.
- **Visible language selections:** Equivalent short language codes in configuration files now match the system language picker.

### Configuration

- The manual `[capture].interval` setting is no longer used; live translation adjusts its capture timing automatically.

## 2.9.1 (2026-08-22)

### Changed

- **SwiftyCrow is now licensed under AGPL-3.0-only:** This release moves the current project code from MPL-2.0 to the GNU Affero General Public License v3. Earlier README and language-model guide contributions remain dual-licensed as marked, and distributions now include exact third-party licenses and source revisions.

### Improvements

- **Legal documents are available in Settings:** About now links to the project source and presents the copyright and warranty notice, AGPL text, and third-party notices inside the app.
- **Every release exposes its corresponding source:** GitHub release notes and the website now link to the tagged source archive and the third-party notice used for that build.

## 2.9.0 (2026-07-30)

### Fixed

- **Live and Capture no longer spin without translating:** Using either one after the app had sat idle could leave a spinner running forever, with no translation, until you closed it and tried again. macOS unloads its text-recognition model when it needs the memory, and reloading it takes tens of seconds — that wait was landing on the capture you had just asked for. SwiftyCrow now loads the model in the background at launch, on wake, and while you drag out a region, so the wait is usually gone before you finish selecting. When it can't be avoided, the capture window and the overlay say **Preparing text recognition** instead of showing a bare spinner.
- **Closing the live overlay now really stops it:** Hiding the overlay only moved its windows offscreen, so their contents kept animating and burning CPU for as long as the app stayed open, and stale results could leak into the next capture. Both windows are released now.
- **The overlay spinner no longer sticks on:** Overlay updates could be applied out of order, which left the spinner running with no lines shown until something else happened to refresh it.
- **Window mode's translation window no longer spins forever:** Its blurred backdrop was restarted on every live capture, so over a large region — where the blur takes longer than the capture interval — it never finished and the window stayed empty.

### Changed

- **A stalled capture reports itself instead of hanging:** Screen capture, text recognition, and translation each have a time budget now, and a stage that stops responding says which one it was. A live capture that stalls fails just that pass and the overlay carries on, rather than stopping for good.

## 2.8.0 (2026-07-15)

### What's New

- **On-demand preset region:** Predefine an area and translate it on demand. The live overlay now remembers its region, so a new **Show / hide overlay** shortcut, or the menu bar's **Show on last region** / **Hide overlay** row, flips the overlay on and off over that same spot without dragging again. Ideal for a game panel or a fixed HUD you only glance at now and then. Turning it off tears the overlay down completely, so no capture, OCR, or translation keeps running until you bring it back. Bind it under `[shortcuts] toggleLiveOverlay` or in Settings → Shortcuts. (#9)

### Changed

- **Redesigned Settings:** Settings now opens as a standard, resizable window with a System-Settings-style sidebar: panes on the left and one grouped form on the right. It also comes forward as a regular app window while open.
- **Tidier live overlay:** The **LIVE** toggle and **×** close button now appear only when the pointer is over the overlay, matching the move handle. The progress spinner covers capture and OCR as well as translation, so a slow first capture shows activity immediately.

## 2.7.0 (2026-06-18)

### What's New

- **In-place vertical translation:** Vertical text is translated in place. Vertical CJK passages, including Japanese and Traditional Chinese, are recognized in reading order and translated with characters stacked top-to-bottom, columns ordered right-to-left, and the source font scale preserved.
- **Structure-aware recognition:** Recognition groups text into reading-order paragraphs, separates ruby (furigana) from the annotated body, and detects each block's direction. Busy pages such as comics and multi-column layouts come out far cleaner.

### Fixed

- **Missing language model guidance:** A missing language model now tells you what to do. When the captured language model is missing, SwiftyCrow shows a "Translation model not installed" hint in region results, the live overlay, window-mode results, and the menu bar. **Open Settings** jumps to the download location, while **Don't show again** dismisses the reminder.

### Changed

- **Document-only recognition:** The Text / Document recognition toggle is gone. Recognition always uses document layout analysis now. A `[recognition]` table in `config.toml` is ignored.

## 2.6.1 (2026-06-13)

### Fixed

- **Shortcut recording isolation:** Recording a shortcut no longer fires other shortcuts. While the recorder is capturing, all global hotkeys are suspended, so pressing a combo that's already bound (e.g. your capture key) records it instead of triggering that action.

## 2.6.0 (2026-06-13)

### ⚠️ Breaking Changes

- **Renamed live overlay shortcut:** `[shortcuts] toggleOverlay` is renamed to `liveOverlay`. It now starts or replaces the live overlay by selecting a region, with Space available to pick a window. An old `toggleOverlay` entry is ignored. Re-add the binding under `liveOverlay` or in Settings → Shortcuts.
- **Removed persistent overlay setting:** `[overlay] enabled` is removed. The overlay no longer has a persistent on/off. You place it by selecting a region/window and close it with the overlay's **×** button. The key is ignored if present.

### What's New

- **macOS-style window selection:** Pick a window like the macOS screenshot tool. While selecting a region, press **Space** to switch to window mode. The window under the cursor highlights, and a click selects it. Region capture grabs that window independently of occlusion, while the live overlay snaps exactly onto it.
- **Drag-to-select live overlay:** Starting a live overlay now works just like a region capture: trigger **Live overlay…** (menu bar or shortcut), drag a region (or Space to pick a window), and an overlay snaps onto your selection and starts translating live immediately. No more "enable the overlay, position the floating panel, then turn on Live."
- **Built-in overlay controls:** The overlay carries an always-visible **LIVE** handle, coloured while live and monochrome when paused, plus an **×** button to close it.

### Changed

- **Always-on click-through behavior:** The overlay is always click-through. Clicks and scrolling pass through to the apps below. Use the LIVE handle to move the overlay and its edges to resize it. The overlay now exists only while a live session is placed, with no persistent panel or idle guide.
- **Reworked shortcut recorder:** A new recorder field (matching the app's Liquid Glass) shows shortcuts with stable English glyphs (e.g. `⌘S`) regardless of the active keyboard layout, records on a single click, flags a combo that's already in use, and clears with a dedicated button. The capture-window Save/Copy keys now live in `config.toml`'s `[shortcuts]` table (with `⌘S`/`⌘C`/`⌘O`/`⌘T` defaults) instead of being stored separately. Global hotkeys are now registered with **Magnet**.

## 2.5.0 (2026-06-09)

### What's New

- **Window live mode:** Live translation can now show in a separate, live-updating window while the overlay stays a thin region frame, so the source app underneath stays visible and usable. Switch between **In-place** and **Window** in the popover, Settings → Overlay, or with the new "Toggle live mode" shortcut.
- **Automatic pass-through:** Pass-through is automatic. Once a translation is on screen, clicks and scrolling pass through to the app underneath while the edges still resize and the badge still drags. Only the idle guide stays interactive.

### Changed

- **Redesigned menu bar popover:** A compact control panel contains Capture Region, an Overlay section for visibility, Live, and display mode, plus a slim footer. The old Recognized and Translated text panels are gone.
- **Refreshed idle overlay guide:** The guide now uses a cleaner, centered card.

### Fixed

- **Reliable update buttons:** The "Check for Updates" buttons could stay disabled. Updater availability now stays current.

## 2.4.1 (2026-06-02)

### Fixed

- **Stable `config.toml` ordering:** The config file's sections and keys were written in a non-deterministic order, churning the file on every change. Keys are now written sorted, so edits produce clean, minimal diffs.

## 2.4.0 (2026-06-02)

### What's New

- **Automatic source detection by default:** SwiftyCrow detects the source instead of requiring a manual choice. Detection runs per line on mixed-language screens, with a whole-capture fallback for short or ambiguous lines. Lines already in the target language stay unchanged.

## 2.3.0 (2026-06-01)

### What's New

- **Pass-through mode:** A new toggle and global shortcut let the overlay forward clicks, scrolling, and dragging to the apps below while the translation stays on top. The edges still resize it, the top-right badge still moves it, and an accent border with a PASS-THROUGH badge shows when enabled.

### Changed

- **One-time idle guide:** The idle guide shows once per enable. It appears when the overlay turns on, then stays out of the way. Toggling Live leaves a transparent frame instead of bringing the guide back.

### Fixed

- **Multi-monitor region capture:** The selector now opens on the screen under the cursor, so the selection and capture target the display you're actually pointing at instead of spanning all of them.

## 2.2.2 (2026-05-29)

### Performance

- **Non-blocking region capture blur:** Region capture no longer stalls while blurring. The blurred backdrop is now built with thread-safe Core Graphics / Core Image off the main thread, so the result window stays responsive while the gaussian blur and per-box compositing run.
- **Faster translation:** All lines are translated in a single on-device translation session (batched) instead of spinning up one session per line. Results still stream in progressively, chip by chip.
- **Reliable translation spinner:** Fixed a case where the translating spinner could stay spinning if a translation errored.

## 2.2.1 (2026-05-28)

### Fixed

- **Full-resolution saved and copied captures:** Saved/copied capture images are now at the original screenshot's resolution. Previously the screen-capture path was bounded by the on-screen window size, so tall captures the window had to shrink were saved at lower resolution. The window now briefly resizes to 1:1 with source pixels for save/copy, then restores.

## 2.2.0 (2026-05-28)

### Highlights

- **Consistent region capture styling:** Region capture now matches the live overlay. Translation chips render as the same Liquid Glass over a blurred backdrop. Save and copy use the on-screen result so the image you keep matches what you saw.
- **Smarter sentence stitching:** OCR lines that are part of one wrapped sentence are merged before translation (trimmed, language-aware joining, no more chopped per-line boxes).
- **Launch at Login:** A new *General* tab in Settings registers SwiftyCrow as a login item via `SMAppService`.
- **About tab:** Version, author, GitHub link, and open-source credits.
- **Sparkle update notes:** The update prompt now links to each release's notes on GitHub.

### Docs

- **Dedicated configuration reference:** Configuration reference moved out of the README. [`docs/CONFIGURATION.md`](https://github.com/PangMo5/SwiftyCrow/blob/main/docs/CONFIGURATION.md) now keeps every key, default, and the shortcut syntax in one place.

## 2.1.0 (2026-05-27)

### What's New

- **Region capture:** Drag to select any area of the screen. It is OCR'd and translated, then shown in a borderless preview window with each line's box **blurred** and the translation drawn on top. `⌘S` saves a PNG (timestamped), `⌘C` copies the image, `⌘O`/`⌘T` copy the original/translated text, and `Esc` closes.
- **Customizable shortcuts:** Configure Capture Region / Toggle Live / Toggle Overlay (global) plus the result-window Save/Copy keys in **Settings → Shortcuts**.
- **Sectioned config:** `config.toml` is now grouped into `[capture]`, `[languages]`, `[overlay]`, `[recognition]`, `[shortcuts]`, `[translation]`, `[updates]`, mirroring the Settings tabs. Window geometry moved out of config into Application Support.
- **Explicit source language:** The "Auto" source option was removed. Pick the language that matches the text (defaults to English).

## 2.0.2 (2026-05-27)

### What's New

- **Scheduled update checks:** A new **Settings → Updates** tab lets you enable automatic background checks and choose an interval of every hour, day, or week. New versions are announced with a notification. Installing stays your choice.

## 2.0.1 (2026-05-27)

### What's New

- **Menu bar overlay control:** Turn the floating overlay on or off straight from the menu bar popover without opening Settings.

### Fixes

- **Automatic updates:** Sparkle now starts correctly because the public key is included in the build.

## 2.0.0 (2026-05-27)

### Highlights

- **In-place per-line translation:** Each recognized line is replaced by its translation on top of the source, sized to the original line height (Apple Translate camera mode style).
- **Floating glass overlay:** A transparent, borderless panel you can drag, resize, and auto-hide on hover. `⌘C` copies the current translation.
- **Live mode:** Re-captures the overlay region on an interval, with a pulsing `LIVE` badge while running.
- **Menu bar agent:** There is no Dock icon. Global shortcuts (Capture Once, Toggle Live, Toggle Overlay) work even with no window open.
- **Automatic source detection and dynamic languages:** Auto source detection uses Vision, and the dynamic language list comes from the installed Apple Translation + OCR languages. Nothing is hardcoded.
- **Per-line translation cache:** Repeat captures of the same screen skip the translation call.
- **Single TOML config:** The config is stored at `$XDG_CONFIG_HOME/SwiftyCrow/config.toml` and stays two-way synced with the in-app Settings.

### Under the hood

- **On-device processing:** Processing is 100% on-device with ScreenCaptureKit + Vision OCR + Apple Translation.
- **Modern macOS 26+ APIs:** Built for **macOS 26+** with the modern `SCScreenshotManager`, `RecognizeTextRequest`, and direct `TranslationSession` APIs.
- **Automatic updates:** Sparkle-powered automatic updates.

## 1.2.0 (2023-02-06)

### Improvements

- **Additional source languages:** Added Korean and Japanese OCR support. [View the change](https://github.com/PangMo5/Swifty-OCR-Translator/commit/86151261978c0ce26b2d608a4f56d950efbbffff).
- **Full changelog:** [Compare v1.1.0 with v1.2.0](https://github.com/PangMo5/Swifty-OCR-Translator/compare/v1.1.0...v1.2.0).

## 1.1.0 (2021-07-14)

### Improvements

- **App icon:** Added the application icon designed by 화라낙현.

## 1.0.1 (2021-07-14)

### Fixes

- **Chinese OCR:** Fixed recognition failing when Chinese OCR was selected.

## 1.0.0 (2021-07-14)

### What's New

- **Initial release:** First public release of Swifty-OCR-Translator.
