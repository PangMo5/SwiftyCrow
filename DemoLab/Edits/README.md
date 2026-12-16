# SwiftyCrow demo exports

The site uses [review-bundle.json](review-bundle.json) and the files in
[media/](media/). Each of the five page languages has five videos, with a
poster, ASS captions, metadata and a narration timeline for each video.

The current exports use revised captions over the original recordings. They
preserve the recorded app interface, translation results, interactions and
timing. When reviewing new wording, distinguish the captions added during
export from labels visible in the recorded app.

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
Simplified Chinese or `/zh-Hant/` for Traditional Chinese (Taiwan). The live
translation gallery shows two examples, with side navigation on desktop and
tabs on smaller screens.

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
