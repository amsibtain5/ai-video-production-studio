# 12 · Video quality check

**Purpose:** prove the final files are correct before anything is uploaded, using FFprobe and FFmpeg checks plus frames you look at.
**Stage:** 9 of 12 (quality assurance), repeated after every export.
**Skills and tools:** FFprobe, FFmpeg (`blackdetect`, `silencedetect`, `ebur128`), `/watch` skill (frames and, with captions, transcript of a local file), `npx hyperframes check`.

## Inputs
- `exports/{EPISODE}/{EPISODE}_final*_*.mp4` and the plan (length, ratio, script).

## Outputs
- `references/{EPISODE}/{EPISODE}_qc.md`: a table of results (pass/fail), the frames you viewed, and open issues.

## Prompt
```text
Run the quality check for {EPISODE}. Do not modify any video; only read and report.

Verify first: list the files in exports/{EPISODE}/ and ask which version to check if there is more than one.

For each file run and tabulate:
1. ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,sample_rate,channels:format=duration,size -of json <file>
   Expect: vertical 1440x2560 / youtube 2560x1440 (1440p finals) / feed 1080x1350; no tool or encoder tags in ffprobe; fps 24 (or the project fps); AAC audio 48 kHz; duration = planned length within 0.1 s; one video and one audio stream.
2. Black frames or gaps: ffmpeg -hide_banner -nostats -i <file> -vf blackdetect=d=0.1:pix_th=0.10 -an -f null -   (the planned dip-to-dark cuts last 0.125 s; report anything longer)
3. Silence gaps: ffmpeg -hide_banner -nostats -i <file> -af silencedetect=noise=-45dB:d=0.7 -vn -f null -   (long silence inside narration is a problem)
4. Loudness and clipping: ffmpeg -hide_banner -nostats -i <file> -vn -af ebur128=peak=true -f null -   (integrated about -14 LUFS, peak below -1 dBFS)
5. Frames: extract 1 frame at 0.3 s, every shot start, and the last second into one contact sheet and describe them (correct order, no broken faces, captions readable and inside the safe area, end card present).
6. Narration check: run whisper on the audio of the final file and compare with references/{EPISODE}/{EPISODE}_script.md (the words must match).
7. Beginning and end: the first frame must already show the hook; the last frame must not be black.
Write references/{EPISODE}/{EPISODE}_qc.md with PASS/FAIL per item and the exact command output for any FAIL. If anything fails, propose the smallest fix and wait for my approval.
```

## Final checklist
| Area | Standard |
|---|---|
| Scene sequence and continuity | shots in script order; same character look throughout |
| Visual consistency | no sudden style or color jumps between clips |
| Audio sync | captions and picture match the narration; no drift |
| Voice clarity | voice clearly above music and ambience |
| Subtitles | accurate text, inside the safe area, readable |
| Format | correct ratio, resolution and frame rate for each file |
| Gaps and artifacts | no unintended black frames, silence gaps, flicker or banding |
| Start and end | hook on frame 0; clean ending with the call to action |

## Check before moving on
- [ ] Every item is PASS, or the open issues are accepted by you.
