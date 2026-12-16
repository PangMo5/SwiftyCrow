# Source review for the 2.11 website

Reviewed on 2026-12-16. The [selected takes](../Edits/selected-takes.json)
contain thirty new camera originals. Each page has a complete story and
five focused examples. None of the thirty camera SHA-256 values occurs in
the preceding twenty-five-video set.

## Recording conditions

The guest recorded its full 1920 × 1200 display at 30 fps with ScreenCaptureKit.
A separate AppKit window displayed [original material](../Fixtures/README.md).
The 2.11 QA build ran the app's selection, recognition pipeline, translation
handling, overlays, windows and clipboard actions in the guest. For this VM
the QA transport sent native requests to Vision and Apple Translation on the
same physical Mac. It returned the live model outputs. No network translation
service, scripted result or pretranslated screen supplied the answers.

The tour and manual used the first QA archive. The remaining four stories
used the build with the vertical copy-order fix. Each scene records its own
archive and executable hashes. The guest clipboard was isolated. The app used
Low latency and a fixed language pair verified through its settings. A neutral
camera check exercised the models before recording. The app's periodic OCR
option was off. The game used a custom ⌃⌥M shortcut. Setup included placing
its translation window beside the dialogue area.

## Review results

- All 12,362 recorded frames decoded. The recorder reported zero missed slots.
  The first shortcut occurred 0.51–0.59 seconds after the first camera frame.
  The first translated ferry notice was observed through accessibility at
  3.32–4.02 seconds, including selection time. These figures describe the
  selected recordings. They cannot predict cold-start latency on another Mac.
- Reviewed full-frame contact sheets, key transitions, clipboard evidence
  and source events. Checked every frame for the screen-recording alert seen
  in rejected takes. No selected take showed it. Rejected attempts also
  included missed pastes, incomplete text, an ambiguous team name, timeouts
  and incorrect reading order. Failed recordings remain outside the exports.
- The ferry moves from east to west and a real click opens the four-minute
  walking route. The manual retains its diagram and two-second instruction.
  The pasted PNG matches the copied image byte for byte.
- All three table rows keep their column relationships and status colors.
  The game shows a separate translation window and a new line after a trusted
  click on the key. The original scene remains visible.
- The lesson plays at 1× with three distinct translated subtitles. It uses a
  high-quality intraframe source with stable caption pixels. Compression
  noise in a different source can cause additional recognition updates.
- The magazine preserves its heading, illustration and vertical text. In every
  language the pasted source matches the authored characters in reading order.
  The English edition has a continuous Japanese paragraph. The Japanese page
  uses Traditional Chinese source text. The other editions use Japanese.

The [specification](../Scenarios/stories-2.11.json) describes the recorded
inputs and actions. The bundle contains the observed event times and language
evidence. Camera originals and detailed local logs stay in ignored QA storage.
The release exports preserve the full frame and original wait times. Editorial
titles, questions and input badges occupy the reserved margins.
