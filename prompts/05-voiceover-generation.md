# 05 · Voiceover generation

**Purpose:** create the narration, one file per shot, and prove it says exactly what the script says.
**Stage:** 5 of 12 (voiceover).
**Skills and tools:** `speak` (Kokoro, local, free), `whisper` (listen-back check), `brand-kit\voice.md`. Alternative: your own or an external recording (approach B).

## Inputs
- `references/{EPISODE}/{EPISODE}_script.md` (final narration lines) and `brand-kit/voice.md` (voice `af_heart`, US English, speed 1.0).
- The project folder `projects/{EPISODE}-{SLUG}/`.

## Outputs
- `projects/{EPISODE}-{SLUG}/assets/voice/b01.wav ... b{NN}.wav` (one per beat).
- `projects/{EPISODE}-{SLUG}/assets/voice/whisper/b01.json ...` (word timings, used to time captions).
- A short report: duration of each file and what Whisper heard.

## Approach A: AI voice (Kokoro, default)
```text
Generate the narration for {EPISODE}. Follow CLAUDE.md.

Verify first: references/{EPISODE}/{EPISODE}_script.md exists; brand-kit/voice.md names the voice; projects/{EPISODE}-{SLUG}/ exists. If assets/voice already has files, list them and ask before replacing any.

1. Put the narration lines (one per beat, exactly as in the script) in a text file, then for each beat run:
   . .\enable-local-tools.ps1; speak "<line>" --voice af_heart -o projects\{EPISODE}-{SLUG}\assets\voice\b0N.wav
2. Measure each file (ffprobe). Every file must be shorter than its shot minus 0.7 s (8 s shots: 7.2 s or less). If one is too long, shorten the text (never speed up the voice) and ask me before changing the script.
3. Run Whisper with word timestamps on each file and compare what it heard with the script:
   . .\enable-local-tools.ps1; whisper projects\{EPISODE}-{SLUG}\assets\voice\b0N.wav --model small --language en --fp16 False --word_timestamps True --output_dir projects\{EPISODE}-{SLUG}\assets\voice\whisper --output_format json
4. Report any word that differs (numbers may differ: "forty" vs "40" is fine). Fix pronunciations by respelling the text, not by editing audio.
Do not change the voice or speed without asking: one voice for the whole channel.
```

## Approach B: recorded or imported voice
```text
I have recorded/imported narration for {EPISODE}: <path>. Verify the file(s) with ffprobe (sample rate, channels, duration). Do not modify the original; work on a copy in projects/{EPISODE}-{SLUG}/assets/voice/.
If it is one long file, run Whisper with word timestamps and split it per beat at the pauses that match the script; show me the cut points before cutting. Remove noise only if I ask. Report duration per beat and any beat longer than its shot.
```

## Voice quality rules
- **Consistency:** one voice per channel; changing it between episodes lowers recognition.
- **Pacing:** brisk is about 200 words a minute; 24 words per 8-second shot is the limit. To slow down, cut words.
- **Pronunciation:** numbers spelled out, no all-caps or acronyms, phonetic respelling for unusual names, then re-check with Whisper.
- **Disclosure:** an AI voice must be disclosed (see `brand-kit/ai-disclosure-checklist.md`).
- **Files:** `b01.wav ... bNN.wav` (mono WAV). Keep originals; the mixed track is built later.

## Check before moving on
- [ ] Whisper's text matches the script for every beat.
- [ ] No beat is longer than its shot.
