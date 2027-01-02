# AI Video Editing Workspace
Windows workspace for AI-generated short videos. Everything is installed **locally in this folder**; nothing is global. Read this file first.

## Every session
- Begin every PowerShell command that uses the tools with `. .\enable-local-tools.ps1;` (each tool call is a fresh shell; never ask me to run it). Use the PowerShell tool, not Bash. Never use the system Node (v10); install nothing globally.
- Tools: FFmpeg/FFprobe, `whisper` (CPU, model small, `--fp16 False`), `yt-dlp`, `npx hyperframes`, `openfilm` (timeline editor shared with the owner; read `skills/openfilm/SKILL.md`; HyperFrames stays the default), `sfx`, `earshot` (makes sound effects from words, offline), `speak`, `export-formats`, `cut-shorts`, `watch`, skills `yt-*` and `motion-design`.
- Details, options, examples: `documentation/video-production-guide.md` (Appendix B commands, E options). Overview `README.md`; actions `documentation/quick-start.md`; one prompt per stage `prompts/00` to `13`.

## Folders (each has a README.md)
`raw/EPxx/` original clips (read-only) · `references/EPxx/` one folder per episode (script, research, brief, audit, Flow prompts) · `references/flow-prompts/` shared Flow guides · `brand-kit/` voice.md, logos, AI checklist · `assets/` music, sfx, images, fonts · `projects/EPxx-slug/` HyperFrames project · `exports/EPxx/` finals and thumbnails · `transcripts/` Whisper · `b-rolls/`, `inspirations/` · `skills/` local skills · `scripts/ tools/ templates/ prompts/ documentation/` framework · `.tools/ .venv/` installed tools, don't touch.
Naming: clip `raw/EPxx/EPxx_Sxx.mp4` (alternate `_alt2`), final `exports/EPxx/EPxx_final_{vertical_9x16,youtube_16x9,feed_4x5}.mp4` (`_v2` for a new version). Thumbnails always go in `exports/EPxx/thumbnails/` as `EPxx_thumb_<ID>_<slug>.png` (1280×720, under 2 MB), never loose in `exports/EPxx/`.

## Channel profile (fill in once per channel; see documentation/new-channel-setup.md)
- Niche `[FILL IN]`, audience `[FILL IN]`, narrator voice `[FILL IN: Kokoro voice, see brand-kit/voice.md]`, look `[FILL IN: references/flow-prompts/style-bible.md]`.
- Characters and recurring sets: register them in `brand-kit/characters/README.md` (C01… people, SET01… places; image prompts in `reference-prompts.md`); each script lists them in its Cast & recurring sets table and tags shots `@ID`; Flow prompts use their @ images in the SUBJECT line. Each episode folder also gets `references/EPxx/EPxx_characters.md`: the IDs it uses, where, and their image prompts copied from the master (`brand-kit/characters/`). Sample: `examples/`.

## Rules for every edit
1. **Never modify `raw/`.** Write new files with a suffix or version.
2. **Ask before downloading** any file, and before deleting anything.
3. **Audio must be CC0 / public domain** (`sfx` enforces it; `earshot` sounds are free to use); log sources in `assets/attributions.md`.
4. **Read `references/flow-prompts/image-video-rules.md` before writing any image or video prompt** (clips, Shorts, thumbnails, reference images); priority order in that folder's `README.md`. Generate Flow clips natively at the publish ratio (16:9 for main videos, 9:16 for Shorts); never crop one from the other. Label AI content before publishing (`brand-kit/ai-disclosure-checklist.md`).
5. **Follow `brand-kit/monetization-guardrails.md` (owner's rules, take priority) and `brand-kit/content-policy.md`** at every stage: licensed footage, fonts, music and graphics only; honest titles and thumbnails; AI disclosure at upload; original researched scripts. Log every external file in `assets/attributions.md`.
   **Check before showing (owner, 2026-12-31; never wait to be told):** before showing any hook, thumbnail, title, script or clip prompt, open the rule files for it in this session (not from memory), test the work line by line, fix what fails, and include a short pass/fail table naming the weakest point. No table means not checked. Change only the part the owner asked about; keep what they already like.
   **Thumbnails and hooks:** read `brand-kit/thumbnail-hook-mindset.md` (the owner's taste) before any thumbnail, title or hook. **Review every hook with `prompts/02b-hook-review.md`** (long videos and Shorts): score it honestly, write three alternatives, and don't record below 80/100. **Three gates, each needs the owner's yes:** (1) title, thumbnail idea and hook approved together before any voice, clip prompt or graphic; (2) a preview of the first 40 seconds before building anything else; (3) the finished opening checked against the final title and thumbnails before export. **Thumbnails are the backbone of every video:** follow the standard in `prompts/10-thumbnail-generation.md` (study proven viral thumbnails first, one giant realistic hero, a hidden part revealed, 0 to 4 words, cinematic light, three different ideas, feed test).
6. **Write every script to `brand-kit/script-architecture.md`**: each beat tagged [HOW]/[WHY]/[WOW], hook rules, open loops all paid off (beat map + loop table at the end of the script).
7. **Audit every episode with `brand-kit/compliance-audit-checklist.md`**: after the script is approved, again before the final render (shot table + assets), and on the upload metadata. Save to `references/EPxx/EPxx_audit.md`; no render or upload while any item is FAIL.
8. After producing a video, check it (duration, a frame or loudness check) before saying it is done. Skills write only; I upload. **All uploads, long videos and Shorts, go through YouTube Studio on the laptop;** the phone is for checking and comments. Every upload package carries the "Where to do what" table and an "End screen and cards" section (what they are, exact times, which video, steps; owner, 2027-01-01) from `documentation/upload-checklist.md`; when a new episode goes public, update the previous one's end screen and card too.

## Token economy
- Answer in at most 5 lines unless I ask for detail. No preamble, no recap of what you just did.
- Use Grep, or Read with offset/limit, not whole files. Never re-read a file already in context.
- Save long output (transcripts, logs, tables) to a file; show the path and a 3-line preview.
- Prefer numbers to pictures: ffprobe or a loudness check first; view frames only when asked or a check fails. Keep `--max-frames` low.
- Send long commands' output to a file; show only the last 10 lines or the error.
- Read a skill's `SKILL.md` only when using it; read `documentation/` and `prompts/` only for the stage I name.
- Ask one question at a time, and only when blocked.

## How I like my videos edited
Subtitles burned in (bold white, black outline, bottom-centre, from Whisper SRT) · chill CC0 music, low volume, fades, ducks under speech · whoosh at the start · copy the video stream when only audio changes, else CRF ~20 · output to a new clearly named file.
Sound design (chosen 2026-12-20): a full CC0 SFX layer, not just one whoosh. Deep whoosh on section/Part changes, light swoosh on motion-graphic moves, soft pops/clicks on labels, icons and counters, a short riser plus low impact on each big number or reveal, and quiet water/ambient beds that match the subject. SFX at least 12 dB under the voice, never two whooshes within 2 s, nothing loud on the key word; no comic sounds (record scratch, alarm). Each script carries a cue sheet.
Not set yet (ask me, then record here): pacing, caption style, intro/outro, colour grade, export settings, aspect ratios.
