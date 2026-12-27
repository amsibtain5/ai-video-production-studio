# 06 · Whisper transcription and subtitles

**Purpose:** produce accurate subtitles or word timings from audio or video, and verify they match what is said.
**Stage:** 6 of 12 (transcription).
**Skills and tools:** `whisper` (OpenAI Whisper, Python, CPU; models cache in `.tools\cache\whisper`), `yt-chapters` (long videos), FFmpeg.

## When to transcribe
- Your own or external **voiceover** (also to time captions).
- A **long video** you will cut into Shorts or add chapters to.
- A **caption-less competitor/reference video** you want to analyse (the `watch` skill uses YouTube captions only).
- **Not needed** for clips with no speech (Flow clips): captions then come from the script.

## Inputs
- An audio or video file, for example `projects/{EPISODE}-{SLUG}/assets/audio/voiceover.wav`.
- Optionally the script to compare with: `references/{EPISODE}/{EPISODE}_script.md`.

## Outputs
- `transcripts/{EPISODE}_{NAME}.srt` and `.vtt` (subtitles), optionally `.json` (word timings) and `.txt`.

## Prompt
```text
Transcribe {FILE} with Whisper. Follow CLAUDE.md (activate first in every command).

Verify first: the file exists; ffprobe shows an audio stream; transcripts/{EPISODE}_{NAME}.srt does not exist yet (if it does, ask before replacing).

Run (model small is the default; use medium for noisy or accented audio, large only for important work):
. .\enable-local-tools.ps1; whisper "{FILE}" --model small --language en --fp16 False --output_dir transcripts --output_format all
(add --word_timestamps True when word-level timing is needed; --output_format can be srt, vtt, json, txt, tsv or all)

Then:
1. Show the first and last 5 cues and the total cue count.
2. Check timing: every cue must start after the previous one ends, no cue longer than 7 seconds, and the last cue must end before the audio ends (compare with ffprobe).
3. If a script exists, compare the text with it and list differences (names, jargon, numbers).
4. Correct the errors in a COPY named transcripts/{EPISODE}_{NAME}.edited.srt; keep the original.
5. Do not invent words for silent sections: Whisper hallucinates over silence ("Thank you.", repeated lines). Flag cues that sit on silence (ffmpeg silencedetect).
```

## Useful options
| Need | Option |
|---|---|
| English only, faster | `--language en` |
| Better accuracy | `--model medium` (slower on CPU) |
| Word timings | `--word_timestamps True` |
| Subtitle formats | `--output_format srt` or `vtt` (or `all`) |
| Long cues | `--max_line_width 42 --max_line_count 2` (needs `--word_timestamps True`) |

## Check before moving on
- [ ] Subtitle text is corrected (check names and numbers) and the original is kept.
- [ ] Timing verified against the audio length.
