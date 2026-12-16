# SwiftyCrow demo exports

The site's [review bundle](review-bundle.json) contains six original recordings
in each of five languages. Each [video](media/) has its own poster, subtitle
track, export metadata and presentation timeline. The opening video and all
five examples were recorded for 2.11. See the [recording review](../docs/STORIES-2.11-REVIEW.md)
for the checks and the limits of the footage.

## Preview the current videos

Run these commands from the repository root.

```sh
swift run --package-path Tools swiftycrow-tools docs
swift run --package-path Tools swiftycrow-tools check
swift run --package-path Tools swiftycrow-tools site --output DerivedData/PageLanguageReview
swift run --package-path Tools swiftycrow-tools serve --output DerivedData/PageLanguageReview --port 8765
```

Choose another port if 8765 is in use. The tools require FFmpeg and ffprobe.
Open `/` for English, `/ko/` for Korean, `/ja/` for Japanese, `/zh-Hans/` for
Simplified Chinese or `/zh-Hant/` for Traditional Chinese (Taiwan). The opening story is at `#demo-tour`.
Capture pairs the camera manual with the meeting table. Live translation
pairs the lecture with the puzzle. The magazine has its own section. Each
example also has a direct link, such as `/ko/#demo-work`.

## Original 2.10.0 review

`multilingual-review.json` records the earlier review. That review kept the
five approved Korean videos and replaced the other 20 with recordings whose
app interface, captions and translations matched each page language. The
Korean and multilingual builds used the same app source and different resources.
Each recording retains the hashes of its own app archive and string catalog.

See the [scenario matrix](../Scenarios/localized-2.10.json),
[page-language review](page-language-2.10-review.md) and
[Korean review](korean-2.10-review.md) for the scope of those checks.
The original review covered 27 tool tests, the generated documents, the
catalogs, the 20 replacement takes and 100 playback checks across browsers
and screen sizes. The 230 app tests had run separately. These results apply
to the exports reviewed at that time.

Camera originals and detailed runtime evidence stay in ignored QA storage.
`web/media/` and `DemoLab/media-manifest.json` describe earlier exports.
The site builder no longer uses them.

The [Swift batch workflow](../docs/SWIFT-WORKFLOW.md) covers recording,
take selection, contact sheets, export and verified installation. Merge the
selected exports into `DemoLab/Edits/review-bundle.json` before validation.
CI checks its portable evidence without requiring local camera originals.
