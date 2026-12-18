<!-- LANGUAGE-LINKS:START -->
[English](CONFIGURATION.md) · [한국어](ko/CONFIGURATION.md) · [日本語](ja/CONFIGURATION.md) · [简体中文](zh-Hans/CONFIGURATION.md) · [繁體中文](zh-Hant/CONFIGURATION.md)
<!-- LANGUAGE-LINKS:END -->

# Configuration

This guide describes the `main` branch. For an earlier release, open this file under the corresponding [release tag](https://github.com/PangMo5/SwiftyCrow/tags).

SwiftyCrow stores your settings in the following file by default.

```
~/.config/SwiftyCrow/config.toml
```

If you set `$XDG_CONFIG_HOME`, SwiftyCrow uses `$XDG_CONFIG_HOME/SwiftyCrow/config.toml` instead.
The app creates the file on first launch and saves changes as you make them. You can also edit the
file while the app is running.

Each table groups related settings from the app.

- **`[capture]`** When to capture an area
- **`[languages]`** Source and target languages
- **`[overlay]`** Live translation display
- **`[shortcuts]`** Global and capture window shortcuts
- **`[translation]`** Translation mode and text recognition
- **`[updates]`** Automatic update checks

SwiftyCrow saves the last translation area separately.

- The position and size of the area are stored in `~/Library/Application
  Support/SwiftyCrow/overlay-frame.json`.

## Shortcut syntax

Write shortcuts in skhd format. Join modifier keys with `+`, then type ` - ` and the main key. If
there are no modifiers, enter just the key.

```
cmd + shift - c
ctrl + alt - space
cmd + ctrl + shift + alt - z
```

The modifiers are `cmd`, `ctrl`, `alt` (Option), and `shift`. Other keys include letters, digits,
`tab`, `return`, `space`, the arrow keys (`left`, `right`, `up`, `down`), and punctuation. To clear
a shortcut, set its value to an empty string.

During live translation, SwiftyCrow checks the screen more often when the content changes and less
often when it’s still. It reuses recognition results for unchanged content and checks again as soon
as scrolling stops. SwiftyCrow ignores the old `[capture].interval` setting and removes it the next
time it saves the file.

## `[capture]`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `freezeBeforeSelection` | bool | `false` | By default, SwiftyCrow captures the area when you finish dragging. Turn on **Freeze screen during area selection** in Settings → General to capture all displays before selecting an area. Menus and popovers remain visible in the snapshot. Window selection and live translation still use the current screen. |

## `[languages]`

The source and target languages each have a table. Set `code` to a BCP 47 language tag, or use
automatic detection for the source. Both languages must support translation on your Mac. The source
also needs text recognition support. Download the models required by your translation mode.

```toml
[languages.source]
code = "auto"

[languages.target]
code = "ko-KR"
```

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `source.code` | string | `"auto"` | The **source language**. The default, `"auto"`, detects the language of each line. To use a fixed language, enter its code, such as `"en-US"`. |
| `target.code` | string | system | The **target language** for translations. Defaults to your Mac’s preferred language. |

## `[overlay]`

Click **Live translation** in the menu bar or use the `liveOverlay` shortcut, then select an area or window. Click the button again to change the selection. Click through the translated text to use the original app. The controls, resize edges, and open popovers respond to clicks in SwiftyCrow. Click **LIVE** to pause or resume and **×** to close.

After selecting an area, use the `toggleLiveOverlay` shortcut or the **Show translation** switch to hide or show the translation. Hiding it stops capture and translation. Showing it again resumes both in the same area. Until you select an area, the switch is disabled and the shortcut has no effect.

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `hideOnHover` | bool | `false` | Hide the translation while the pointer is over it so you can read the original. |
| `liveMode` | string | `"inPlace"` | Use `inPlace` to show the translation over the original text. With `window`, only a thin border marks the selected area and the translation appears in a separate window. |

## `[shortcuts]`

Write shortcuts in the skhd format shown above. Omitted settings use the defaults, including ⇧⌘1 for capture and ⇧⌘2 for live translation. SwiftyCrow keeps any shortcuts you set. An empty string clears a shortcut even if it has a default.

**Global shortcuts** work even when you’re using another app.

| Key | Action |
| --- | --- |
| `selectRegion` | Drag to capture an area, or press Space and click a window. |
| `liveOverlay` | Choose an area or window for live translation, or select a new one. |
| `toggleLiveOverlay` | Hide or resume live translation in the **last selected area**. Hiding it stops capture and translation. |
| `toggleLive` | Pause or resume live translation without closing it. |
| `toggleLiveMode` | Switch between showing the translation over the original and in a separate window. |

**Capture window shortcuts** work only when the capture window is active. The table lists the
defaults.

| Key | Action | Default |
| --- | --- | --- |
| `regionSave` | Save the image | `cmd - s` |
| `regionCopyImage` | Copy the image | `cmd - c` |
| `regionCopyOriginal` | Copy the original text | `cmd - o` |
| `regionCopyTranslation` | Copy the translation | `cmd - t` |

```toml
[shortcuts]
selectRegion = "cmd + shift - c"
liveOverlay = "cmd + shift - o"
toggleLiveOverlay = "cmd + shift - k"
toggleLive = "cmd + shift - l"
toggleLiveMode = "cmd + shift - m"
```

> **In 2.6.0,** `toggleOverlay` was renamed to `liveOverlay`. SwiftyCrow ignores `toggleOverlay`.
> Use `liveOverlay` to set the shortcut.

## `[translation]`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `strategy` | string | `"lowLatency"` | Use `lowLatency` for speed. Choose `highFidelity` to use Apple Intelligence on supported Macs with macOS 26.4 or later. The selected model must be available. SwiftyCrow won’t switch modes automatically. |
| `keepOCRReady` | bool | `false` | To reduce the wait after a break, SwiftyCrow reads built-in sample text about every 10 minutes and when the display wakes. It skips this after recent use, during display sleep or Low Power Mode, and when the Mac is hot or low on memory. This may use more power. It never captures your screen for this task. |

## `[updates]`

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `automaticChecks` | bool | `true` | Periodically check for new releases in the background. |
| `checkInterval` | string | `"daily"` | Set the update check interval to `hourly`, `daily`, or `weekly`. |
