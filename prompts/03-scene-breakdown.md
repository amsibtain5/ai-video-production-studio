# 03 · Scene breakdown

**Purpose:** convert the approved script into a shot list with exact filenames, durations and continuity notes, so every later step has a single map from script to files.
**Stage:** 3 of 12 (scene breakdown).
**Skills and tools:** none required; uses `references/{EPISODE}/{EPISODE}_script.md`, `references/flow-prompts/style-bible.md` and `references/flow-prompts/cinematography-guide.md`.

## Inputs
- Approved `references/{EPISODE}/{EPISODE}_script.md`.
- `references/flow-prompts/style-bible.md` (look, characters, things to avoid).

## Outputs
- The shot table inside `references/{EPISODE}/{EPISODE}_brief.md` (section 3), one row per shot.
- A list of continuity rules (characters, locations, props, time of day) at the end of the brief.

## Prompt
```text
Break {EPISODE} into shots using references/{EPISODE}/{EPISODE}_script.md and references/flow-prompts/style-bible.md.

Verify first: both files exist. If references/{EPISODE}/{EPISODE}_brief.md already has a filled shot table, show it and ask before replacing.

Produce a table with one row per beat:
shot id (S01..S{N}) | start time | narration (verbatim from the script) | what is visible | camera | lighting/time of day | who is in frame | expected file name raw/{EPISODE}/{EPISODE}_Sxx.mp4

Rules:
- Exactly one action per shot (8 seconds each); no shot depends on text being readable on screen.
- Choose the camera (shot size, angle, one move) for each beat with references/flow-prompts/cinematography-guide.md, and vary the framing from shot to shot.
- People other than the main character appear as silhouettes, legs or backs only, to avoid faces drifting between clips.
- Name the reference images each shot needs (e.g. @[name]_front) and which one leads.
- List continuity risks (props that must match across shots, lighting changes, location changes) and how a prompt will keep them consistent.
- Total duration must equal the narration plan; say if it does not.
- Clip chains (see brand-kit/script-architecture.md): for every CHAIN shot add END FRAME and START FRAME lines; the START FRAME repeats the previous END FRAME word for word, with the same @IDs. Max 3 clips per chain. Say how each is made in Flow: Extend the previous clip, or upload its last frame as the first frame
  (extract it with: ffmpeg -sseof -0.1 -i raw\{EPISODE}\{EPISODE}_Sxx.mp4 -frames:v 1 projects\{EPISODE}-slug\frames\Sxx_last.png; never write into raw\).
  In the edit: drop the duplicated frame at each seam, and add a 2-4 frame dissolve only if light or colour jumps.
Write it into references/{EPISODE}/{EPISODE}_brief.md section 3. Do not generate prompts yet.
```

## Check before moving on
- [ ] Shot count = beat count; every shot has a file name that matches the convention `{EPISODE}_Sxx.mp4`.
- [ ] No shot needs two actions or readable text.
- [ ] Every chained shot's START FRAME matches the previous END FRAME; no chain longer than 3 clips.
