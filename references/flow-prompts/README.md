# flow-prompts
Everything about generating clips in Google Flow, so results stay consistent and nothing is lost.

**If two files disagree, the higher one wins:**
1. `brand-kit/monetization-guardrails.md`, `brand-kit/content-policy.md`
2. `brand-kit/thumbnail-hook-mindset.md` (thumbnails and hooks)
3. `image-video-rules.md` (how every prompt is written)
4. `style-bible.md` (the channel's own details)
5. `cinematography-guide.md` (camera words)
6. `prompt-template.md` (simple text-only clips)

| File | Use |
|---|---|
| `image-video-rules.md` | **Read first.** The main rules for every image and video prompt: image first for hooks, key shots and returning places; text only for simple shots. |
| `style-bible.md` | One description of your channel's look and recurring characters. Paste its key lines into every prompt so clips match. |
| `prompt-template.md` | A short structure for a simple text-only clip. |
| `cinematography-guide.md` | Camera angles, shot sizes, movements, lens, lighting and vertical-framing vocabulary for the `CAMERA:` line, with examples per story beat. |
| `clip-log.csv` | One row per generated clip: prompt, settings, verdict, where it was used. Open in Excel. Starts empty (header only). |
| `../EPxx/EPxx_prompts.md` | Created per episode by `prompts/04-ai-video-generation-prompts.md` in that episode's folder: one ready-to-paste Flow prompt per shot. |

## Workflow
1. Write or update the episode plan in `references/` (script, shot list).
2. For each shot, write the prompt to `image-video-rules.md` (simple shots: `prompt-template.md`), generate in Flow, then add a row to `clip-log.csv`.
3. Download the keepers into `raw/EPxx/` (Flow clips are source material; never edit them in place). Name them like `EPxx_S03_v2.mp4` (shot 3, version 2) and record that name in the log.
4. Before editing, check each clip for glitches (extra fingers, warped text, flicker, mismatched audio). Anything doubtful: regenerate rather than hide it in the edit.
5. Edit, then export with `export-formats` (see CLAUDE.md).

Check your Flow plan's terms for watermark and commercial-use rules before publishing.
