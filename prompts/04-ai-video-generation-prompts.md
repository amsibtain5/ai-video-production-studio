# 04 · AI video generation prompts (Google Flow)

**Purpose:** write one Flow prompt per shot, keep characters consistent with reference images, and log every clip.
**Stage:** 3 to 4 of 12 (prompts and generation). Claude writes the prompts; **you** run them in Flow (Claude cannot operate Flow).
**Skills and tools:** `references/flow-prompts/prompt-template.md`, `style-bible.md`, `cinematography-guide.md`, `clip-log.csv`. No skill is required.

## Inputs
- Shot table in `references/{EPISODE}/{EPISODE}_brief.md`.
- `references/flow-prompts/style-bible.md` and the reference images (e.g. `@[name]_front`, `@[name]_three-quarter`, `@[name]_face`, saved copies in `assets/images/`).
- Flow settings: Orientation vertical (9:16), 8 seconds, 2 to 4 outputs per prompt (set in the generation settings at the bottom of the prompt box).

## Outputs
- `references/{EPISODE}/{EPISODE}_prompts.md`: Step 0 (reference images, if new), the settings checklist, and one prompt block per shot.
- `references/{EPISODE}/{EPISODE}_characters.md`: the character and set IDs this episode uses, the shots each appears in, and their reference-image prompts copied from `brand-kit/characters/reference-prompts.md` (the master).
- One row per shot in `references/flow-prompts/clip-log.csv` (verdict `pending`).

## Prompt
```text
Write the Flow prompts for {EPISODE}. Use references/flow-prompts/prompt-template.md (fields SUBJECT, ACTION, SETTING, CAMERA, STYLE, AUDIO, AVOID) and references/flow-prompts/style-bible.md.

Verify first: the shot table in references/{EPISODE}/{EPISODE}_brief.md exists; the style bible exists; list which reference images exist in assets/images/. If references/{EPISODE}/{EPISODE}_prompts.md or rows for {EPISODE} in clip-log.csv already exist, ask before changing them.

Rules:
- One prompt per shot, 9:16, about 8 seconds. In SUBJECT define a recurring character ONLY through its @reference images ("[Character] exactly as shown in @a, @b and @c"), led by the view that matters for that shot. Keep the full description only in style-bible.md as the fallback.
- STYLE line copied word for word from the style bible. AUDIO: ambient sound only, "no music, no speech" (narration and music are added in editing).
- No readable text in the picture (write scribbles or leave it to an overlay). Crowds as silhouettes.
- Say what changes during the clip (one action), the camera (shot size, angle and exactly one move, using references/flow-prompts/cinematography-guide.md), and the lighting.
- Add a Step 0 block with the reference-image prompts only if the character is new.
- Append one row per shot to references/flow-prompts/clip-log.csv: date, episode, clip_file (raw/{EPISODE}/{EPISODE}_Sxx.mp4), shot, version 1, the full one-line prompt, 9:16, 8, model blank, verdict pending.
Do not run anything in Flow. Tell me the order to generate: reference images first, then S01 to S{N}.
```

## After generating (you)
1. Download the keepers into `raw/{EPISODE}/` and name them `{EPISODE}_S01.mp4` ... (alternates `{EPISODE}_S01_alt2.mp4`). Never edit files in `raw/`.
2. Write the Flow model you used in `clip-log.csv` (column `flow_settings_or_model`).
3. Validate each clip (below), then set the verdict to `keep` or `redo`.

## Validate clips (prompt to give Claude)
```text
Check every clip in raw/{EPISODE}/ with ffprobe (width x height, fps, duration, audio stream) and make a contact sheet of 3 frames per clip. Report any clip that is not 1080x1920, differs in fps or length, or shows glitches (warped hands or faces, garbled text, flicker). Update the verdict column in clip-log.csv only for clips I confirm.
```

## Check before moving on
- [ ] Same character look in every shot that has the character (compare the contact sheet).
- [ ] All clips have the same size and frame rate (a mix of fps causes judder).
