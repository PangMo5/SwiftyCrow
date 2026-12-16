# SwiftyCrow Demo Lab

Internal recording and review guidance. Keep this README and `docs/` in English.
The app, film titles, and film captions support `en`, `ko`, `ja`, `zh-Hans`, and
Taiwan-centered `zh-Hant`, following [LOCALIZATION.md](../docs/LOCALIZATION.md).

The website opens with a ferry notice. A passenger reads a change of pier
and clicks the new destination without closing the translation. Five shorter
stories show a camera manual, a table on a shared screen, subtitles, a puzzle
and a magazine. Each of the five languages has six distinct recordings.

The camera records the entire desktop of an isolated macOS guest. An independent
source window supplies the material. The app selects its pixels and produces
the translation. In the 2.11 recording setup the native Vision and Translation
requests run on the same Mac outside the guest. The [review](docs/STORIES-2.11-REVIEW.md)
explains the local QA transport, real clipboard checks and timing limits.

- `Localization/Films.json`: complete film titles and captions for all five locales.
- `Localization/Narration.json`: localized chapter titles and step captions burned
  into the films. Shortcut badges come from the actual input timeline.
- `Fixtures/Stories/` and [the recording specification](Scenarios/stories-2.11.json)
  define the sources and actions. The [language matrix](Fixtures/README.md) lists
  input and output languages. Earlier source assets remain available for 2.10.
- `source-sample.html`: legacy smoke-test source for the original UI collection
  runner; it is not an input to the current feature films.
- `Recorder/`: Swift recording and native input tools, derived from Tatami's
  Demo Lab working tree. It exposes `DemoRecorder`, `demokey`, `ui-probe`, and
  the SwiftyCrow scene runner `demoqa`, plus local `HostRecorder`, `RecorderRelay`
  and `HostMouseRelay` tools for native host capture with measured clock alignment. The `StoryWindow` target displays the new material.
- `../Tools/`: Swift localization, full-frame video auditing, export verification,
  and website assembly. No Python or Node automation runtime is required.
- [Recording and review](docs/RECORDING.md): VM ownership, permissions, reproduction,
  visual review, and the evidence boundary.
- [Reading scenarios](docs/SCENARIOS.md): the product purpose, continuous tour,
  focused feature films, and the visible outcome each must establish.
- [Current exports](Edits/README.md) and [review bundle](Edits/review-bundle.json)
  with camera sources, app builds, checksums and recording metrics.

Lead with a question the viewer wants answered. Start the first action in
the first second. Keep real waits and clicks in the recording. Show a single
outcome per feature, and use the surrounding website copy to explain where
the feature helps. The localized READMEs link to each example directly.

```sh
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/LocalizedSite
swift test --package-path Tools
```

Run these commands from the repository root. Camera originals, full screenshots,
accessibility snapshots and guest logs stay in ignored `DerivedData/QA/`.
Reviewed videos, posters and their supporting files belong in `DemoLab/Edits/media/`.

The exporter draws titles in the reserved top and bottom margins using
AppKit and FFmpeg. The ASS sidecar preserves cue text, emphasis, positions
and timings. Older timelines use FFmpeg's libass filter. See
[the export guide](../Tools/README.md) for tooling and fonts.

The encoder preserves every frame, the entire desktop and the original timing.
The top corners show chapter titles and the shortcuts actually used. The
bottom margin holds the captions. Use the recorded settings when describing
shortcuts, since a take may use different keys from a new installation.

See [the maintained Swift batch workflow](docs/SWIFT-WORKFLOW.md) for explicit
take selection, contact sheets, export, review bundle merging, and verified asset
installation. The current complete bundle is `DemoLab/Edits/review-bundle.json`;
CI checks its portable evidence without requiring local camera originals.
