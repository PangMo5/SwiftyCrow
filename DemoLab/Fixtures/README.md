# Original inputs for page-language demos

The fixtures contain only authored source material. SwiftyCrow recognizes and
translates their rendered pixels while the camera records the desktop.

The current [film catalog](../Localization/Films.json) requires the actual
translation target to match the page language, including Chinese script variants.
UI and caption localization alone is insufficient.

| Page | Ferry, manual, table, video and game | Magazine input | Translation output |
| --- | --- | --- | --- |
| English | Korean | Japanese | English |
| Korean | English | Japanese | Korean |
| Japanese | English | Traditional Chinese | Japanese |
| Simplified Chinese | English | Japanese | Simplified Chinese |
| Traditional Chinese | English | Japanese | Traditional Chinese |

## Prepare the story window

In a dedicated working directory, copy `Fixtures/Stories/` and the two
images `Fixtures/glass-observatory.png` and `Fixtures/riverside-bookshop.png`,
preserving their paths from Demo Lab. Generate the Korean departure board
and the two silent source movies on macOS with FFmpeg installed. From the
repository root, use a fresh output directory for `$stage`.

```sh
mkdir -p "$stage/Fixtures"
cp -R DemoLab/Fixtures/Stories "$stage/Fixtures/"
cp DemoLab/Fixtures/glass-observatory.png DemoLab/Fixtures/riverside-bookshop.png "$stage/Fixtures/"
mise exec -- swift DemoLab/Fixtures/Stories/HarborSource.swift "$stage/Fixtures/Stories/harbor-ko.html"
for language in en ko; do
  mise exec -- swift DemoLab/Fixtures/Stories/Daylight.swift --source-language "$language" --output "$stage/Fixtures/Stories/sunlight-$language.mp4"
done
mise exec -- swift build --package-path DemoLab/Recorder --product StoryWindow
```

Run the built `StoryWindow` executable in the guest from `$stage` with
`FILM SOURCE_LOCALE PAGE_LOCALE`, for example `layout ja ko` or
`tour ko en`. It expects a single 1920 × 1200 display. Keep clipboard
sharing off. Use the language identifiers `ko`, `en`, `ja` and `zh-Hant` for
the material. The page locale uses the five catalog identifiers. The source
window reads a new token and command from `cue.txt`, such as `1 focus`,
`2 play` for the movie, `3 changed` for the ferry or `4 quit`. It writes
`source-state.json` with the current source geometry. The capture and
magazine notebooks accept a real ⌘V after the note has been opened.

The [story specification](../Scenarios/stories-2.11.json) records the hashes
for this set. Keep generated input movies in the working directory. Only
the final camera exports go in [the media folder](../Edits/media/).

## Earlier 2.10 material

`LocalizedSources/ko/` holds the authored Korean leaflet, manual, science movie,
and source-text catalog used by the independent game renderer.
`LocalizedSources/zh-Hant/` holds the Chinese magazine used for the Japanese page.
The baseline English/Japanese artwork remains unchanged for the approved Korean
recordings. Original game/background photographs are shared across inputs.

The source application only displays original content through AppKit and
AVPlayerView. It never supplies OCR, translation, or clipboard results. Use
`--source-language ko-KR` for its Korean movie/game sources and `en-US` for the
baseline sources. `manifest.json` hashes the assets and generator sources.

Example source generation:

```sh
swift DemoLab/Fixtures/GenerateScenarios.swift --output DemoLab/Fixtures/LocalizedSources/ko --images travel-leaflet.png,camera-manual.png --source-language ko-KR --text-catalog DemoLab/Fixtures/LocalizedSources/ko/source-text.json
swift DemoLab/Fixtures/GenerateScienceVideo.swift --output DemoLab/Fixtures/LocalizedSources/ko/science-light.mp4 --text-catalog DemoLab/Fixtures/LocalizedSources/ko/source-text.json
swift DemoLab/Fixtures/GenerateScenarios.swift --output DemoLab/Fixtures/LocalizedSources/zh-Hant --images chinese-magazine.png --magazine-name chinese-magazine.png --source-language zh-Hant --text-catalog DemoLab/Fixtures/LocalizedSources/zh-Hant/source-text.json
```

Refresh the source manifest after intentional source changes. Preserve each
recorded source-manifest snapshot rather than pretending older takes used new
assets. The earlier fixed-pair `scenarios.json` and departure scene remain only
for reproducing the previous recordings.
