# SwiftyCrow Demo Lab

Internal recording and review guidance. Keep this README and `docs/` in English.
The app, film titles, and film captions support `en`, `ko`, `ja`, `zh-Hans`, and
Taiwan-centered `zh-Hant`, following [LOCALIZATION.md](../docs/LOCALIZATION.md).

Five demos cover a harbor trip, a camera manual, an educational video, a
vertical magazine page and an interactive game conversation. SwiftyCrow runs
in a dedicated Tart macOS guest. Preview and DemoScenes display the original
material. Vision reads text from the screen and Apple Translation translates
it into the page language. TextEdit and Preview receive the actual clipboard
output. The recorder never supplies recognized text, translations or app state.

- `Localization/Films.json`: complete film titles and captions for all five locales.
- `Localization/Narration.json`: localized chapter titles and step captions burned
  into the films. Shortcut badges come from the actual input timeline.
- `Fixtures/`: original raster documents, source movie, game artwork, independent
  native source app, scenario definitions and a SHA-256 manifest. The
  [language matrix](Fixtures/README.md) lists the inputs and output for
  each page, including the Korean sources used on the English page.
- `source-sample.html`: legacy smoke-test source for the original UI collection
  runner; it is not an input to the current feature films.
- `Recorder/`: Swift recording and native input tools, derived from Tatami's
  Demo Lab working tree. It exposes `DemoRecorder`, `demokey`, `ui-probe`, and
  the SwiftyCrow scene runner `demoqa`, plus local `HostRecorder`, `RecorderRelay`
  and `HostMouseRelay` tools for native host capture with measured clock alignment.
- `../Tools/`: Swift localization, full-frame video auditing, export verification,
  and website assembly. No Python or Node automation runtime is required.
- [Recording and review](docs/RECORDING.md): VM ownership, permissions, reproduction,
  visual review, and the evidence boundary.
- [Reading scenarios](docs/SCENARIOS.md): the product purpose, continuous tour,
  focused feature films, and the visible outcome each must establish.
- [Current exports](Edits/README.md) and [review bundle](Edits/review-bundle.json)
  with camera sources, app builds, checksums and recording metrics.

The website introduces screen translation before showing specific uses.
Describe how people select an area or window for a capture, then how live
translation updates the text in that selection. Use the video descriptions
to explain examples such as subtitles and game dialogue. Each language has
its own recordings, and the localized READMEs link to those demos.

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/LocalizedSite
swift test --package-path Tools
```

Run these commands from the repository root. Camera originals, full screenshots,
accessibility snapshots and guest logs stay in ignored `DerivedData/QA/`.
Reviewed videos, posters and their supporting files belong in `DemoLab/Edits/media/`.

Exports also retain the exact ASS subtitle sidecar. Install FFmpeg with libass
and select it through `SWIFTYCROW_FFMPEG` when it is not the default `ffmpeg`:

```sh
export SWIFTYCROW_FFMPEG=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
```

The encoder preserves every frame, the entire desktop and the original timing.
The top corners show chapter titles and the shortcuts actually used. The
bottom margin holds the captions. Use the recorded settings when describing
shortcuts, since a take may use different keys from a new installation.

See [the maintained Swift batch workflow](docs/SWIFT-WORKFLOW.md) for recording/resume, explicit
take selection, contact sheets, export, review bundle merging, and verified asset
installation. The current complete bundle is `DemoLab/Edits/review-bundle.json`;
CI checks its portable evidence without requiring local camera originals.
