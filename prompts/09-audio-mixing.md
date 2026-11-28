# 09 · Audio mixing: voice, music, sound effects

**Purpose:** a clear voice over quiet music and meaningful sound effects, consistent loudness, no clipping, only licensed audio.
**Stage:** 7 of 12 (music and SFX) and part of editing.
**Skills and tools:** `sfx` (CC0 search and download, Openverse), FFmpeg (`loudnorm`, `ebur128`), `export-formats` (matches loudness), `/media-use` (optional, HeyGen needs sign-in).

## Inputs
- Narration files and the master project.
- A mood description for the music ("soft, slow, hopeful"), and the list of visual events that deserve an SFX.

## Outputs
- Downloaded audio in `assets/music/` and `assets/sfx/`, sources logged in `assets/attributions.md`.
- A mix recorded in the project (levels written in `projects/{EPISODE}-{SLUG}/index.html`), exports normalised to -14 LUFS.

## Prompt
```text
Mix the audio for {EPISODE}. Follow CLAUDE.md. Only CC0/public-domain audio is allowed (the sfx tool enforces it).

Verify first: narration exists; list what is already in assets/music and assets/sfx and reuse it where it fits. Ask before downloading anything new or replacing a file.

1. Find music: . .\enable-local-tools.ps1; sfx search "{MOOD}" --music   then sfx get <n> --music (pick a track at least as long as the video). Find SFX the same way (sfx search whoosh; sfx get <n>). Confirm each download is CC0 in assets/attributions.md.
2. Place the SFX on visible actions only (start whoosh, door unlock, alarm), never on every cut.
3. Levels (starting values, adjust by measurement): narration 1.0 (about -16 LUFS alone), clip ambience 0.4, music 0.12 with 2 s fade-in and 4 s fade-out, SFX 0.6. The voice must stay clearly on top: music should sit about 15 dB below the narration.
4. After rendering, export with export-formats (it normalises to -14 LUFS). Measure the result:
   ffmpeg -hide_banner -nostats -i <file> -vn -af ebur128=peak=true -f null -
   Targets: integrated -14 LUFS (within 1), peak below -1 dBFS. Report numbers.
5. Check the voice is audible: compare mean volume while narrating vs between lines (volumedetect on short segments).
```

## Rules
- **Clipping:** peaks must stay below -1 dBFS; lower the music or SFX, do not raise the master.
- **Copyright:** use CC0 audio from `sfx`. Music from TikTok/Instagram libraries can only be added inside those apps. Never use commercial tracks, even for "a few seconds".
- **Ducking:** with a continuous voice, keep the music low instead of ducking; for sparse speech use FFmpeg `sidechaincompress`.
- **Record keeping:** `assets/attributions.md` lists every file, creator and licence.

## Check before moving on
- [ ] Integrated loudness about -14 LUFS, peak below -1 dBFS.
- [ ] Voice clear; no SFX masks a spoken word.
