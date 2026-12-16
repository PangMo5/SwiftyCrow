# SwiftyCrow tools

The Swift tools validate app translations, generate localized documents,
build and preview the website, prepare Sparkle notes and verify video
exports. Dependencies stay separate from the app and the offline recorder.

Run these commands from the repository root with the project’s pinned
Xcode toolchain. The package requires Swift 6.4 or later.

```sh
swift run --package-path Tools swiftycrow-tools check
swift test --package-path Tools
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools site --output DerivedData/Site
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/Site --port 8085
```

`collect-docs` and `collect-web` collect English source units without inventing
translations. `sync-app --stringsdata <directory>` reconciles compiler output;
`check-app --stringsdata <directory>` rejects missing or stale runtime keys.
Run `docs` after reviewing catalog changes. `docs --check` validates generated
files without writing them.

The preview server binds only to loopback and serves files from the selected
output directory. It supports the byte ranges used by video players. Stop the
foreground process with Control-C.

`appcast-notes --output <appcast.xml> --version <version>` embeds release notes
for all five locales, collecting patches back to the start of that minor series.
It preserves enclosure attributes and fails if the requested notes are absent.

`export-video --source <original.mov> --film <id> --locale <locale> --poster-seconds <time>
--review-report <report>` exports an already reviewed camera original. It verifies
recorder status and drops, preserves the full frame and timeline, completely
decodes the H.264 output, and writes hashes and recording metrics beside it.
Visual review remains a separate requirement.

The [2.11 stories](../DemoLab/docs/SCENARIOS.md) have a `story` presentation
timeline. AppKit draws their localized titles, emphasis and recorded key
badges in the reserved margins. FFmpeg composites them over the full camera
take at 1920 × 1200 and 30 fps. Fontconfig checks subtitle glyph coverage.
An editable ASS sidecar carries the same cue text, timing, emphasis and
positions. The icon and individual key shapes belong to the rendered titles.

The earlier presentation format burns the ASS sidecar with FFmpeg's `ass`
filter. For those recordings, set `SWIFTYCROW_FFMPEG` to a build with
libass when needed.

Use `select-takes`, `export-batch`, and `merge-review-bundle` to assemble current
review media. The selection pins each camera original and its independent
runtime, language, narration, and review evidence. `verify-media` checks the
complete bundle; `install-assets` copies it into a fresh verified directory.
The former single-archive `media-manifest` command has been replaced by this
workflow. Historical publication manifests remain as evidence, not as input to
the current assembler. See the maintained workflow below for complete commands.

The initial migration preserved the existing translated documents byte for byte.
Swift Testing covers translation contracts, generated output, release metadata
and media ranges. On macOS, JavaScriptCore also exercises the website's actual
`docs.js` grouping and failure behavior without a separate Node test runner.

`audit-video --source <movie> --output <review-directory>` uses AVFoundation on
macOS to inspect every decoded frame and produce full-frame contact sheets. It
records pixel hashes, exact duplicates, timestamps and dark/magenta counts, and
preserves full-resolution frames with the largest counts. Inspect the images;
the command deliberately leaves visual acceptance pending. Row padding is removed
before hashing so decoder allocation details cannot masquerade as visual changes.

## Review one language before producing the others

`docs --locale ko` and `check --locale ko` generate/check only Korean document
outputs and text catalogs while preserving the other generated documents.
App strings are checked in English and the selected locale; film and narration
catalog checks still run across all languages. `site --locale ko --media-root <directory> --output <preview>`
builds only Korean pages and selects `<directory>/ko/{film}.{mp4,jpg}`. It omits
other language navigation in that isolated preview. With these options omitted,
the full-language delivery checks and assembly remain unchanged. Site assembly
uses `ffprobe` to show the duration of each bundled video in the gallery.

The [Korean review](../DemoLab/Edits/korean-review.json) records the
original frame ranges and shortcut timings. The tour ends after pasting
the translation into a note. The live demo ends after the second caption.
The [current exports](../DemoLab/Edits/README.md) cover all five languages.

Use `SWIFTYCROW_REVIEW_LOCALE=ko mise run build` to check Korean in a Debug
build. The script validates the catalog and compiler-extracted strings for
English and Korean. Omit the override to check every language. Release builds
always require all five languages.

See [the maintained Swift batch workflow](../DemoLab/docs/SWIFT-WORKFLOW.md) for recording/resume, explicit
take selection, contact sheets, export, review bundle merging, and verified asset
installation. The current complete bundle is `DemoLab/Edits/review-bundle.json`;
CI checks its portable evidence without requiring local camera originals.

## Release preflight

Build release notes, What's New, and the release PR inventory from
`git diff <previous-public-tag>..HEAD`, including changes already on `main`.
Keep uncommitted preparation changes separate until they are part of the
candidate commit; a branch-only PR diff is not the full release inventory.
Describe the final user-visible capability. Fixes made while building a feature
that was absent from the previous public tag belong in that feature's description,
not as separate fixes to an experience users never received. Reserve fix entries
for problems that can be traced to the previous published version.

Default site assembly verifies `DemoLab/Edits/review-bundle.json` and uses its
approved `DemoLab/Edits/media` assets. CI and deployment invoke that same default
path. `--media-root` is reserved for explicitly selected review batches.
`check-release --version 2.10.0 --allow-unreleased` checks the exact version's notes in all five
languages without touching an appcast. A candidate heading may retain
`(Unreleased)` during preparation; replace it with the publication date and
regenerate documents before tagging. Without `--allow-unreleased`, a missing
publication date fails the check. The release workflow validates notes and
builds the site before importing signing credentials or publishing artifacts.
