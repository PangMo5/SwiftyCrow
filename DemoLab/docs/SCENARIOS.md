# Six ways to read a screen

Start with a question and show the person finishing the task. Keep the
first shortcut within one second of the first camera frame. Leave the app's
actual response time intact, including the interval between the end of a
selection and the first readable result. Each story should work on mute.

| Film | Opening question | What the viewer should see |
| --- | --- | --- |
| `tour` | Where do I catch the last ferry? | Select the notice once. It changes from east to west. Click the translated West pier button and follow the four-minute walking route. End with a short on-device message. |
| `capture` | How long do I hold this button? | Read the two-second instruction, keep the camera diagram and paste the actual translated image into a notebook. |
| `work` | Can I read a table I can’t select? | Capture the shared document. Its heading, three tasks, teams and color-coded status labels remain in place. |
| `live` | Do I need to rewind? | Select only the subtitles during playback. Three consecutive lines translate while the sun sets and the shadow grows. |
| `compare` | Can I see the game and read the dialogue? | Move the translation to a separate window. Read the clue, click the key by the telescope and read the next line in the same window. |
| `layout` | How do I save a vertical passage? | Capture the horizontal title and the vertical text together. Copy the original and paste it in reading order, starting with the rightmost column. |

The [source specification](../Scenarios/stories-2.11.json) records fixture
digests, required events, the display geometry and the chords used in the
recordings. A shortcut shown in a clip can be a custom binding. The [language
matrix](../Fixtures/README.md) and [film catalog](../Localization/Films.json)
pair each UI language with foreign material. English uses Korean sources
and a Japanese magazine. Japanese uses a Traditional Chinese magazine.
The translation and editorial captions must match the page language.

## Source material and verification

Use the independent source window for the departure notice, notebook,
movie, meeting and game. It may change its own state and receive a paste
when the user presses the paste shortcut. Keep every OCR and translation
result inside the real product pipeline. Never type an expected result
into the notebook or paint it over the video.

Before export, verify app language pickers, the recorded input events,
each translated state, clipboard bytes where applicable and the final scene.
Inspect the complete frame through transitions. Reject clips with alerts,
missing source text, corrupted restoration, obscured controls or skipped
outcomes. A translated sentence in an accessibility snapshot alone cannot
establish visual quality. Review wording against the visible result in each
language. Keep a separate record of rejected takes.

See [the 2.11 review](STORIES-2.11-REVIEW.md) and [the media workflow](SWIFT-WORKFLOW.md).
The [2.10 recording review](../Edits/page-language-2.10-review.md) documents
the earlier five-film set, including its different clipboard examples.
