# 07 · Video editing and composition

**Purpose:** join the approved clips, add narration, captions, sound and graphics, and render a master video that follows the script.
**Stage:** 8 of 12 (editing and composition).
**Skills and tools:** `/hyperframes` (composition and render), `/hyperframes-cli`, `/openfilm` (optional: when the owner wants to edit on a timeline by hand), FFmpeg, `export-formats`, `cut-shorts`. Graphics detail: prompt 08. Audio detail: prompt 09.

## Inputs
- Approved clips `raw/{EPISODE}/{EPISODE}_S01.mp4 ...` (verdict `keep` in `clip-log.csv`).
- Narration `projects/{EPISODE}-{SLUG}/assets/voice/` and script `references/{EPISODE}/{EPISODE}_script.md`.
- Music/SFX in `assets/` (CC0 only) and brand elements in `brand-kit/`.

## Outputs
- HyperFrames project `projects/{EPISODE}-{SLUG}/` (clips are copied into `assets/clips/`; `raw/` is never changed).
- Master render `projects/{EPISODE}-{SLUG}/renders/{EPISODE}_master.mp4`.
- Final exports in `exports/{EPISODE}/` (names below).

## Prompt: build the master
```text
Edit {EPISODE}. Follow CLAUDE.md and use the hyperframes skill (read it first) and the motion-design skill for timing.

Verify first, and stop to ask if anything fails:
- Every clip raw/{EPISODE}/{EPISODE}_S01..S{N}.mp4 exists, all are the same size/fps (ffprobe), and clip-log.csv marks them keep.
- Narration files and the script exist. projects/{EPISODE}-{SLUG}/ exists. If renders/{EPISODE}_master*.mp4 already exists, do NOT overwrite it: write {EPISODE}_master_v2.mp4 and tell me.

Sample shot first: finish ONE typical shot completely (clip, graphics, captions, sound), render only that shot, show it to me and wait for my OK on the style. Then build the rest.

Build, in this order:
1. Copy (not move) the clips into projects/{EPISODE}-{SLUG}/assets/clips/S01..S{N}.mp4.
2. Sequence the clips back to back in script order; every cut lands where the script beat changes. Use hard cuts or a short dip-to-dark; no crossfades between different worlds. Keep the original speed unless I ask.
3. Add narration (beat N starts about 0.4 s into shot N), music at a low level with fade in/out, and a whoosh at the start (prompt 09 sets levels).
4. Captions timed to the narration and a small "AI-GENERATED STORY" badge, inside the TikTok/Reels/Shorts safe area (prompt 08).
5. Run: npx hyperframes check --json  (fix every error and read every warning), then npx hyperframes snapshot at the start of each shot, the middle, and the last second. Look at the frames.
6. Show me the preview (npx hyperframes preview --background) and wait for my OK before the delivery render.
7. Render with low memory: npx hyperframes render --quality looks --workers 1 -o renders\{EPISODE}_master.mp4
   For a video over about 3 minutes, render in parts instead (see "Rendering in parts" below).
8. Look for frozen pictures in the master:
   ffmpeg -hide_banner -nostats -i <file> -vf "scale=640:-2,freezedetect=n=0.001:d=2" -an -f null -
   List every still moment of 2 s or more with its time. Fix it (slow push-in, moving detail, shorter shot) unless the script plans a hold there.
Report duration (must equal the planned length within 0.1 s), size, fps and audio loudness.
```

## Prompt: platform exports
```text
Export {EPISODE} for every platform from projects/{EPISODE}-{SLUG}/renders/{EPISODE}_master.mp4:
. .\enable-local-tools.ps1; export-formats "projects\{EPISODE}-{SLUG}\renders\{EPISODE}_master.mp4" --out-dir "exports\{EPISODE}" --name {EPISODE}_final
(captions are already burned in; do NOT pass --srt.) If exports\{EPISODE}\{EPISODE}_final_* exists, use --name {EPISODE}_final_v2 instead of overwriting.
Then run the quality check from prompts\12.
```

## Rendering in parts (long videos)
So that a small change does not mean a full render again:
- Split the project into parts of one or a few shots, cutting only on hard cuts. Render each part without sound to its own file (enders/parts/P01.mp4 ...), all with the same size, fps and quality settings.
- Join the parts with FFmpeg's concat without re-encoding, then add the full audio mix once, over the joined picture. Never cut the audio into parts: it causes clicks at the joins.
- Check that the frames of the joined file equal the sum of the parts, and look at one frame on each side of every join.
- After a change, render only the parts it touches (P07_v2.mp4), then join and check again. If a shot's length changes, every later sound and caption time changes too: rebuild the audio mix and any part with captions after it.

## Editing rules that keep continuity
- Keep story order exactly as in the script; never reorder shots to fix pacing without asking.
- Do not trim a clip below its action (check frames at the cut).
- Captions are the only text on screen unless the script says otherwise.
- Output names: `{EPISODE}_final_vertical_9x16.mp4`, `_youtube_16x9.mp4`, `_feed_4x5.mp4`; a new version adds `_v2`, `_v3`.

## Check before moving on
- [ ] `npx hyperframes check` shows no errors.
- [ ] Master length matches the plan; you approved the sample shot and the preview.
- [ ] No unplanned frozen picture of 2 s or more; if rendered in parts, frame count and joins checked.
