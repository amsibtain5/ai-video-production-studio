# AI Video Editing Workspace

This folder is my AI video-editing workspace (Windows). Everything is installed **locally in this folder**; nothing is global. Read this file first in every session.

## Start of every session
Run `. .\enable-local-tools.ps1` (PowerShell) or `enable-local-tools.cmd` (cmd). It puts the local Node 24, FFmpeg, Python venv (Whisper, yt-dlp), HyperFrames and the `sfx` command on PATH for that terminal only. Do not install anything globally and do not use the system Node (v10). **Each tool call starts a fresh shell, so activation does not carry over: begin every PowerShell command that uses these tools with `. .\enable-local-tools.ps1;`** (e.g. `. .\enable-local-tools.ps1; whisper "raw\EPxx\clip.mp4" ...`). Never ask the user to run it for you. It is PowerShell-only: use the PowerShell tool, not Bash.

## Folder map — where my files live
| Folder | What goes there |
|---|---|
| `raw/` | Original clips, **episode-wise** (`raw/EPxx/`). Read-only: never edit or overwrite. |
| `references/` | Scripts, notes, docs, research for a video |
| `inspirations/` | Videos/edits/styles I like, with notes on why |
| `brand-kit/` | Logos, intro/outro, colours, fonts reference, caption style |
| `assets/music`, `assets/sfx`, `assets/images`, `assets/fonts` | Reusable media for edits |
| `skills/` | My own reusable editing skills/workflows |
| `projects/` | One working folder per episode (HyperFrames projects, SRTs, working audio) |
| `exports/` | Finished rendered videos, subtitles, thumbnails |
| `b-rolls/` | Cutaway and supporting footage |
| `tools/` | Scripts (`sfx.py`). `.tools/` holds portable Node/FFmpeg, `.venv/` holds Python packages. Don't touch. |
| `transcripts/` | Whisper output (`.txt`, `.srt`) |

Each folder has a `README.md` describing it.
## Tools
- **FFmpeg / FFprobe**: cut, convert, mix audio, burn subtitles.
- **Whisper** (`whisper`, CPU): transcription and SRT. Default model `small`, `--fp16 False`.
- **yt-dlp**: downloads (wrapper already passes the local Node).
- **HyperFrames**: `npx hyperframes` — HTML to video (`init`, `lint`, `preview`, `render`).
- **sfx**: `sfx search <words> [--music]`, `sfx get <n> [--music]`.
- **watch skill** (`skills/watch/`, from github.com/bradautomates/claude-video v0.3.2, MIT; `.claude/skills/watch` is a junction to it): to "watch" a YouTube URL or local video, run `. .\enable-local-tools.ps1` then `watch "<url-or-file>" --question "..."` (`--detail transcript` = captions only, `--max-frames N`). Read the report, then view the frame paths it lists. Its config is in `.tools\home\.config\watch\.env` (engine local, no speech fallback). YouTube captions are used when present; for local files or caption-less videos there is no transcript, so run `whisper` on the file separately. Options: `skills/watch/SKILL.md`.

## Google Flow clips and multi-platform publishing
My clips are generated in Google Flow (AI video) and posted to YouTube, TikTok, Instagram and Facebook.
- **Prompts and consistency:** `references/flow-prompts/` (style-bible.md, prompt-template.md, clip-log.csv). Log every generated clip. Flow downloads go to `raw/EPxx/` and are never edited in place.
- **Character reference images:** `[FILL IN: character name and the @ names you created in Google Flow, e.g. @name_front, @name_three-quarter, @name_face]`. In prompts, a recurring character is defined only by these @ images in the SUBJECT line ("[Character] exactly as shown in @name_front, ...") with no repeated text description; the full sentence lives in `references/flow-prompts/style-bible.md` as the master/fallback. If Flow uses other names, find and replace them in the episode's prompts file and `clip-log.csv`. A finished sample is in `examples/`.
- **Channel profile (fill in once per channel):** niche `[FILL IN]`, audience `[FILL IN]`, narrator voice `[FILL IN: Kokoro voice, see brand-kit/voice.md]`, look `[FILL IN: see references/flow-prompts/style-bible.md]`.
- **Ratio and model:** generate Flow clips natively at the ratio I will publish (currently 9:16 for Shorts/TikTok/Reels); do not plan to crop 9:16 from 16:9. Platforms accept any AI model's file, so choose the Flow model by quality, length options and credit cost (Veo 3.1 for 8-second shots; Omni Flash 1.2 for Agent editing/Extend) and record it in `clip-log.csv`. In Flow the aspect ratio control is called Orientation, in the generation settings at the bottom of the prompt box.
- **Export for all platforms:** `export-formats <master.mp4> [--srt subs.srt] [--targets youtube,vertical,feed] [--fit blur|crop] [--caption-style bold|yellow]` creates `exports/<name>/` with 16:9 (YouTube), 9:16 (Shorts/TikTok/Reels) and 4:5 (Facebook/Instagram feed) versions, audio normalised to -14 LUFS, captions placed above app UI on vertical formats.
- **Shorts from a long video:** `/yt-shorts` picks the moments from a transcript, then `cut-shorts <long.mp4> --clips "01:10-01:55,03:20-04:05@left" --srt transcripts/<name>.srt` (or `--clips-file clips.txt`, one `START-END [@focus] [label]` per line) cuts each one, crops to 9:16 around the chosen focus (`@left`, `@center`, `@right` or 0.0 to 1.0; `--fit blur` keeps the whole frame), burns in captions re-timed from the full SRT, matches loudness, and saves `exports/<name>/shorts/` plus `shorts.csv`. The crop is a fixed window and does not follow the subject, so frame key action in the centre third when generating 16:9 clips.
- **Episode build pattern:** clips `raw/EPxx/EPxx_Sxx.mp4` -> HyperFrames project `projects/EPxx-slug/` (clips + music + whoosh, animated captions inside the TikTok/Reels/Shorts safe area, AI-generated badge, end card) -> master `projects/EPxx-slug/renders/EPxx_master.mp4` -> `export-formats` -> `exports/EPxx/EPxx_final_*.mp4`. For an AI voiceover use the local Kokoro voice chosen in `brand-kit/voice.md`: `speak "text" --voice <voice> -o out.wav` (wraps `npx hyperframes tts`; model ~340 MB lives in `.tools/cache/hyperframes/tts`, Python packages in `.venv`, `HYPERFRAMES_PYTHON` set by activate). Keep per-shot narration files in `projects/EPxx-slug/assets/voice/`, get word timings with Whisper, and time captions to the voice (an optional per-episode build script can generate the files; the sample `projects/EP01-unit7/build_ep01.py` shows one way). Captions come from `references/EPxx_script.md`. Render with `--workers 1` (low memory). Label the voice as AI-generated when posting. Step-by-step prompts: `prompts/`.
- **Before publishing:** go through `brand-kit/ai-disclosure-checklist.md` (label AI content on every platform, check Flow plan terms and watermark, check glitches, keep videos original enough for monetisation).
- In-app music (TikTok/Instagram) can only be added inside those apps; for exports use CC0 audio from `sfx`.

## Motion design skill (local)
`skills/motion-design/` (from github.com/LottieFiles/motion-design-skill v1.0.0, MIT, reviewed and unmodified; `.claude/skills/motion-design` is a junction to it) gives timing, easing, choreography and emotion-to-motion guidance. Use it when designing animated captions, titles, end cards and transitions in HyperFrames. It is written for UI animation, so adapt its ranges to video, and if it disagrees with the HyperFrames skills, HyperFrames' rules win for rendering.

## YouTube skills (local)
Eleven `yt-*` skills (script, package, edit, comment, plan, viral, retention, shorts, seo, chapters, audit) from github.com/jakeschincariol/youtube-agent-skill (MIT) live in `skills/yt-*`; `.claude/skills/yt-*` are junctions so Claude Code loads them from this workspace only (not installed globally). They write only; I upload. Their Python tools run with the workspace venv, e.g. `.\.venv\Scripts\python.exe .claude\skills\yt-script\hookscore.py --hook "..."`. They read my voice profile from `brand-kit/voice.md`, which is the channel's voice profile template (narrator type, language, Kokoro voice). Fill in its `[FILL IN]` lines when the channel's niche and voice are final. Source and the one local change are noted in `skills/yt-agent-skill.SOURCE.txt`.

## Rules for every edit
1. **Never modify `raw/`.** Always write new files (originals stay safe). Name outputs with a suffix or version: `EPxx_final.mp4`, `EPxx_final_v2.mp4`.
2. **Ask before downloading** any file, and before deleting anything.
3. **Audio must be CC0 / public domain only** (no credit, no creator strikes). `sfx` already enforces this. Log sources in `assets/attributions.md`.
4. Keep chat output short (I care about token use): save long outputs (transcripts, logs) to files and show only a short preview.
5. After producing a video, check it (duration matches, a frame or audio level check) before saying it's done.

## How I like my videos edited
Known preferences (from past edits):
- **Subtitles burned in**: bold white text, black outline, bottom-centre, from Whisper SRT.
- **Background music**: chill, CC0, low volume, fades in/out, **ducks under speech**.
- **Whoosh SFX** at the start of the video.
- Video stream copied when only audio changes (no needless re-encode); otherwise high quality (CRF ~20).
- Output next to a clearly named new file, never over the original.

To fill in (update this list as I tell you):
- Pacing / jump-cut style: _not set_
- Caption style (font, colour, size, word-by-word or full lines): _not set_
- Intro / outro: _not set (put files in `brand-kit/`)_
- Colour grade / look: _not set_
- Export settings (resolution, fps, codec): _not set (default: keep source)_
- Aspect ratios needed (16:9, 9:16 Shorts): _not set_

## Typical workflow
1. Clips go to `raw/EPxx/`.
2. Transcribe with Whisper into `transcripts/` (or `projects/EPxx/`).
3. Create/edit in `projects/EPxx-.../` (FFmpeg or HyperFrames).
4. Add music/SFX from `assets/` (use `sfx` to get more).
5. Burn subtitles, render, verify, save to `exports/`.

## Reference
- **Overview and setup for newcomers:** `README.md`.
- **Start here:** `documentation/quick-start.md` (copy-paste actions) and `documentation/video-production-guide.md` (architecture, install, folders, skills, 12-stage workflow, reach framework).
- **Prompts:** `prompts/01` to `13` (one per production stage). **Scripts:** `scripts/setup-video-production.ps1` (new machine, `-DryRun` first), `verify-environment.ps1`, `new-episode.ps1`. **Templates:** `templates/`.
- File naming: chosen clip `raw/EPxx/EPxx_Sxx.mp4`, alternates `EPxx_Sxx_alt2.mp4`, finals `exports/EPxx/EPxx_final_{vertical_9x16,youtube_16x9,feed_4x5}.mp4` (`_v2` for a new version).