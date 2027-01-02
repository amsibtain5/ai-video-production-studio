# Video Production Guide

The reference for the AI video production environment in this folder: what is installed, where files live, which skill or command to use at each stage, and how to produce a video from idea to upload.

- **Audited:** 2026-11-18 on Windows 11 Pro (build 26200), 64-bit. Versions below are what was found installed.
- **Labels:** **[Existing]** was already in the environment. **[Added]** was created while writing this guide. **[Proposed]** is a suggestion that is not applied.
- **Quick use:** see `documentation/quick-start.md`. **New machine:** see section 1.4 and `scripts/setup-video-production.ps1`.

## Contents
1. [Part 1: The environment](#part-1-the-environment) — architecture, installation, directories, skills, configuration, troubleshooting
2. [Part 2: End-to-end workflow](#part-2-end-to-end-workflow) — 12 stages from idea to publication
3. [Part 3: Reach optimization framework](#part-3-reach-optimization-framework)
4. [Appendix](#appendix) — naming conventions, command reference, limits

---

# Part 1: The environment

## 1.1 Introduction and architecture

**What this framework does.** It turns a video idea into finished, platform-ready vertical videos (YouTube Shorts, TikTok, Reels, Facebook) using AI-generated clips from Google Flow, an AI narrator, animated captions, music and sound effects. Everything except Flow, Claude sign-in and the final upload runs locally in this folder.

**How the pieces fit.**
- **Claude Code** (the Claude desktop app, Code tab) is the orchestrator. It reads `CLAUDE.md` at the start of every session, loads the local skills from `.claude/skills/`, and runs commands in PowerShell. Because each command starts a fresh shell, every command begins with `. .\enable-local-tools.ps1;`.
- **FFmpeg / FFprobe** cut, convert, mix, normalise and check audio and video.
- **HyperFrames** renders HTML to video: it assembles the clips, narration, music, animated captions and overlays into the master video.
- **Whisper** transcribes speech (voice-over checks, subtitles, word timings). **Kokoro** (through `speak`) generates the narration locally.
- **Skills** add expertise per stage (research, script, packaging, motion, retention). **Tools in `tools/`** add repeatable commands (`sfx`, `export-formats`, `cut-shorts`, `collect_viral_data.py`).

```mermaid
flowchart TB
  subgraph YOU["You (manual steps)"]
    FLOW["Google Flow: generate clips"]
    STUDIO["Upload and publish"]
    DATA["Export YouTube Analytics"]
  end
  subgraph CC["Claude Code in the project folder"]
    RULES["CLAUDE.md rules"]
    SKILLS["Skills in .claude/skills"]
    prompts["prompts/ library"]
  end
  subgraph LOCAL["Local tools, switched on by enable-local-tools.ps1"]
    FFMPEG["FFmpeg and FFprobe"]
    HF["HyperFrames and Chrome"]
    WHISPER["Whisper"]
    KOKORO["Kokoro voice: speak"]
    UTIL["sfx, export-formats, cut-shorts, yt-dlp"]
  end
  CC -->|runs commands| LOCAL
  YOU -->|clips into raw/| CC
  CC -->|final videos in exports/| YOU
  DATA -->|CSV into references/| CC
```

**How assets move from raw input to the published video.**

```mermaid
flowchart LR
  A["Idea and research<br/>references/"] --> B["Script and shot list<br/>references/"]
  B --> C["Flow prompts<br/>references/flow-prompts/"]
  C --> D["Clips from Flow<br/>raw/EPxx/"]
  D --> E["Narration, music, SFX<br/>projects/.../assets, assets/"]
  E --> F["HyperFrames edit<br/>projects/EPxx-slug/"]
  F --> G["Master render<br/>projects/.../renders/"]
  G --> H["Platform exports<br/>exports/EPxx/"]
  H --> I["Thumbnail and metadata<br/>exports/EPxx/thumbnails, references/"]
  I --> J["Upload by hand"]
  J --> K["Analytics review<br/>references/EPxx/EPxx_analytics/"]
  K --> A
```

**Which skill or tool serves which stage.**

| Stage | Skills | Tools and commands |
|---|---|---|
| 1 Idea and research | `/yt-viral`, `/yt-plan` | `tools/collect_viral_data.py` |
| 2 Script | `/yt-script` | `hookscore.py` |
| 3 Scene breakdown, 4 Flow prompts | none | `references/flow-prompts/` files (you run Flow) |
| 5 Voiceover | `/media-use` (optional) | `speak`, `whisper` |
| 6 Transcription | `/yt-chapters` (long videos) | `whisper` |
| 7 Music and SFX | `/media-use` (optional) | `sfx`, FFmpeg |
| 8 Edit and motion graphics | `/hyperframes`, `/hyperframes-registry`, `/motion-design` | `npx hyperframes`, FFmpeg, `export-formats`, `cut-shorts` |
| 9 Quality check | `/watch` | `ffprobe`, FFmpeg filters, `npx hyperframes check` |
| 10 Thumbnail | `/yt-package` | FFmpeg, headless Chrome |
| 11 Metadata | `/yt-package`, `/yt-seo`, `/yt-chapters` | `title.py` |
| 12 Publication | `/yt-comment` (replies) | manual upload |
| After publishing | `/yt-retention`, `/yt-audit`, `/yt-plan` | `retention.py` |

## 1.2 Prerequisites and installation

### What is installed on this machine (audited)

| Dependency | Purpose | Version found | Where / how installed | Verify | Needed? |
|---|---|---|---|---|---|
| Windows 11 Pro, PowerShell | Run everything | build 26200; PowerShell 7.2.6 and Windows PowerShell 5.1 | built in | `$PSVersionTable.PSVersion` | Mandatory (5.1 or newer) |
| Claude Code | Orchestrator | Claude desktop app 5.11492.5.0; **`claude` CLI not installed** | desktop app (user-level) | desktop: open Code tab. CLI: `claude --version` | Mandatory (paid Claude plan) |
| Python | Creates the venv | 3.13.5 | user-level (`...\Programs\Python\Python313`) | `python --version` | Mandatory once (3.10 to 3.13) |
| Python venv `.venv` | Whisper, yt-dlp, Kokoro | Python 3.13.5 | **project-level**, `.venv/` | `.\.venv\Scripts\python.exe --version` | Mandatory |
| openai-whisper | Transcription (CPU) | 20250625 | venv, `requirements.txt` | `whisper --help` (after activate) | Mandatory |
| torch (CPU build) | Whisper engine | 2.15.0+cpu | venv, from the PyTorch CPU index | `pip show torch` | Mandatory |
| yt-dlp | Download metadata/videos | 2026.10.26 | venv | `yt-dlp --version` | Optional (research, `watch`) |
| kokoro-onnx, soundfile | AI voice | 0.6.1, 0.14.0 | venv | `speak --list` | Optional (only if you use AI voice) |
| Node.js | Runs HyperFrames | **24.22.3 portable**; system Node is v10.15.1 (too old, not used) | **project-level**, `.tools\node` | `.tools\node\node.exe --version` | Mandatory (22 or newer) |
| npm | Installs HyperFrames | 11.19.1 (portable) | with portable Node | `npm --version` (after activate) | Mandatory |
| FFmpeg, FFprobe | Media processing | 9.0.2 (gyan.dev essentials) | **project-level**, `.tools\ffmpeg\bin` | `ffmpeg -version` | Mandatory |
| HyperFrames | Composition and render | 0.9.46 | **project-level**, `node_modules` (npm) | `npx hyperframes --version` | Mandatory |
| OpenFilm | Timeline editor shared with Claude | 0.5.8 | **project-level**, `node_modules` (npm); its browser and settings in `.tools\` | `openfilm doctor` | Optional to use |
| Chrome headless shell | HyperFrames renderer | 152.0.7977.30 | **user-level** cache `~\.cache\hyperframes\chrome` | `npx hyperframes doctor` | Mandatory (auto-downloaded) |
| Whisper "small" model | Transcription model | cached (about 672 MB incl. smaller models) | `.tools\cache\whisper` | `verify-environment.ps1` | Downloads on first use |
| Kokoro voice model | AI voice | cached (337 MB) | `.tools\cache\hyperframes\tts` | `verify-environment.ps1` | Downloads on first use |
| Git | Version control | 2.53.0 | user-level | `git --version` | Optional (folder is not a repository yet) |
| winget | Installs software | 1.29.380 | Windows | `winget --version` | Optional |
| VS Code, Docker, WSL | Present, **not used** by this workflow | n/a | user-level | n/a | Not needed |

Not installed (and not needed): ImageMagick, SoX, ExifTool, MediaInfo, a standalone `claude` CLI.

### What needs an account or a subscription

| Service | Used for | Status |
|---|---|---|
| Claude plan (Pro, Max, Team, Enterprise or Console) | Claude Code (the free claude.ai plan does not include it, per the official setup page) | **Required**, signed in on this machine |
| Google Flow | Generating video clips and reference images | **Required, manual** (no automation here); check your plan's terms and watermark rules |
| YouTube, TikTok, Instagram, Facebook accounts | Publishing, analytics | **Required, manual**; no publishing API is configured |
| HeyGen (via `/media-use`) | Optional music catalog, voices, assets | Not configured; every use of it is optional (local alternatives exist) |
| Gemini API key (via `/watch`) | Optional cloud video understanding | Not configured; `/watch` runs in local mode |

### Works locally with no API key
FFmpeg, Whisper, Kokoro voice, HyperFrames render, `sfx` (Openverse, CC0 only), `export-formats`, `cut-shorts`, `yt-dlp` metadata, all `yt-*` scripts, `motion-design`.

### Install a dependency (Windows, PowerShell)
Use `scripts\setup-video-production.ps1` for everything below in one go (section 1.4). Manual equivalents, from official sources:

| Dependency | Command or procedure | Configuration | Common problem |
|---|---|---|---|
| Claude Code (desktop app) | Download from <https://claude.com/download>, sign in | none | needs a paid plan |
| Claude Code (CLI, optional) | `winget install Anthropic.ClaudeCode` or `irm https://claude.ai/install.ps1 \| iex` ([official setup](https://code.claude.com/docs/en/setup)) | open a new terminal; run `claude` and sign in | "claude not recognized": the install folder is not on PATH yet, open a new terminal |
| Python | `winget install --id Python.Python.3.13 --exact --scope user` | tick "Add python.exe to PATH" if using the installer | Microsoft Store stub opens instead: install the real Python |
| Python venv | `python -m venv .venv` | none | none |
| Whisper and PyTorch (CPU) | `.\.venv\Scripts\python.exe -m pip install torch --index-url https://download.pytorch.org/whl/cpu` then `-m pip install -r requirements.txt` | FFmpeg must be on PATH (activate does this) | torch is a large download (several minutes) |
| Node.js (portable) | download `node-v24.x-win-x64.zip` from <https://nodejs.org/dist/latest-v24.x/>, check SHA256 in `SHASUMS256.txt`, unzip to `.tools\node` | none | system Node v10 gets used if `enable-local-tools.ps1` was not run |
| FFmpeg (portable) | download `ffmpeg-release-essentials.zip` from the Windows builds linked on <https://ffmpeg.org/download.html> (gyan.dev), check its `.sha256`, unzip to `.tools\ffmpeg` | `HYPERFRAMES_FFMPEG_PATH` and `HYPERFRAMES_FFPROBE_PATH` (set by activate) | HyperFrames ignores plain PATH entries for FFmpeg |
| HyperFrames | `npm install hyperframes` (with portable Node on PATH) | Chrome downloads on first render, or `npx hyperframes browser ensure` | some npm install scripts are skipped with a notice (harmless) |
| Kokoro voice | `pip install kokoro-onnx soundfile` (in the venv) | `HYPERFRAMES_PYTHON` points to the venv Python (set by activate) | error "kokoro-onnx not installed": activate was not run |
| yt-dlp | in `requirements.txt` | `enable-local-tools.ps1` wrapper passes the local Node as JavaScript runtime | HTTP 403: `pip install -U yt-dlp` |

**Verify everything:** `.\scripts\verify-environment.ps1` (27 checks, read-only).

## 1.3 Directory structure

### The actual structure [Existing, plus Added items]

```text
<project-folder>\   (any name and drive, e.g. D:\AI-Video\)
├── CLAUDE.md                     rules Claude Code reads every session
├── enable-local-tools.ps1 / enable-local-tools.cmd   switch the local tools on for one terminal
├── requirements.txt              pinned Python packages
├── package.json, package-lock.json   HyperFrames dependency
├── raw\                          original clips, per episode (EP01\ ...)
├── references\                   research, scripts, briefs, logs
│   └── flow-prompts\             style bible, prompt template, prompts, clip log
├── brand-kit\                    voice.md, AI-disclosure checklist (logos go here)
├── assets\                       music\ sfx\ images\ fonts\ + attributions.md
├── projects\                     one HyperFrames project per episode
├── exports\                      final videos and thumbnails per episode
├── transcripts\                  Whisper subtitles
├── skills\                       local skills (each has a SKILL.md)
├── tools\                        sfx.py, export_formats.py, cut_shorts.py, collect_viral_data.py
├── inspirations\, b-rolls\       empty (README only)
├── documentation\  scripts\  prompts\  templates\  logs\     [Added]
├── examples\                     a finished sample channel (style bible, voice) to copy the structure from
├── .claude\skills\               13 links to skills\ (rebuilt by setup)
├── .tools\  .venv\  node_modules\    installed tools and caches (rebuilt by setup)
└── (optional older test material, if present: sample videos, research notes, older setup files)
```

### What each folder is for

| Folder | Purpose and contents | Stage | Created by | Keep or clean |
|---|---|---|---|---|
| `raw/` | Original Flow clips, e.g. `raw/EPxx/EPxx_S01.mp4` to `S08.mp4`. **Never edited.** Move loose downloads into the right episode folder by hand | 4 | You (downloads) | **Keep, back up** |
| `references/` | `episode-log.csv`, `content-plan.md`; one folder per episode, `references/EPxx/`, holding everything for that episode: `EPxx_script.md`, `EPxx_research.md`, `EPxx_brief.md`, `EPxx_audit.md`, `EPxx_prompts.md` (Flow), `EPxx_viral_data.json`, `_metadata.md`, `_qc.md` | 1 to 12 | Claude and you | Keep |
| `references/flow-prompts/` | Shared Flow guides: `image-video-rules.md` (main prompt rules, read first), `style-bible.md` (template to fill in), `prompt-template.md`, `cinematography-guide.md`, `clip-log.csv` (episode prompts live in `references/EPxx/`) | 3, 4 | Claude and you | Keep |
| `brand-kit/` | `voice.md` (voice profile template to fill in), `ai-disclosure-checklist.md`; logo, intro/outro, colors go here | all | You and Claude | Keep |
| `assets/music`, `assets/sfx` | CC0 audio from `sfx` (one track, one whoosh so far) | 7 | `sfx` tool | Keep; sources in `attributions.md` |
| `assets/images` | Your character reference images (front, three-quarter, face) saved from Google | 4 | You (from Google) | Keep |
| `assets/fonts` | Empty (README) | 8 | You | Keep |
| `projects/EPxx-slug/` | HyperFrames project: `index.html`, `compositions/` (captions, overlays), `assets/clips` (copies), `assets/audio`, `assets/voice` (b01 to b08.wav and `whisper/*.json`), `renders/` (master videos), an optional per-episode build script, plus HyperFrames' own `AGENTS.md`/`CLAUDE.md` | 5 to 8 | Claude | Keep; caches `.hyperframes/`, `.transcode-cache/`, `.waveform-cache/` can be deleted; test audio files can be deleted |
| `exports/EPxx/` | `EPxx_final_*` (and `_v2`, `_v3` versions) in vertical, youtube, feed; `thumbnails/` | 9 to 12 | `export-formats`, Claude | Keep the latest; older versions can be archived |
| `transcripts/` | Subtitles. Whisper `.srt` and `.txt` output | 6 | Whisper | Clean up the old files if not needed |
| `skills/` | 13 local skills (11 `yt-*`, `watch`, `motion-design`) with license and source notes | all | Added from GitHub | Keep |
| `tools/` | The four scripts behind `sfx`, `export-formats`, `cut-shorts` and research collection | 1, 7, 8 | Claude | Keep |
| `.claude/skills/` | Junctions so Claude Code finds the skills | all | `setup` script | Rebuilt automatically |
| `.tools/` | Portable Node and FFmpeg, model caches, `home\` (watch config) | all | `setup` script | Rebuilt; about 1.4 GB |
| `.venv/`, `node_modules/` | Python and npm packages | all | `setup` script | Rebuilt; about 1 GB |
| `documentation/` | This guide and `quick-start.md` | all | Added | Keep |
| `scripts/` | `setup-video-production.ps1`, `verify-environment.ps1`, `new-episode.ps1` | setup | Added | Keep |
| `prompts/` | 13 reusable prompts | all | Added | Keep and adapt |
| `templates/` | CSV headers, episode brief, `.gitignore` template | 1, setup | Added | Keep |
| `logs/` | Setup logs and reports; `backups/` holds copies of files changed during this work | setup | Added | Safe to clean old logs |
| `inspirations/`, `b-rolls/` | Empty so far | 1, 8 | You | Optional |

### Where each kind of file goes

| Kind of file | Location |
|---|---|
| Raw and generated clips | `raw/EPxx/` |
| Voiceovers, recordings | `projects/EPxx-slug/assets/voice/` (originals of external recordings stay untouched; work on copies) |
| Background music, SFX | `assets/music/`, `assets/sfx/` |
| Images, fonts | `assets/images/`, `assets/fonts/` |
| Reference material, scripts | `references/` |
| Prompts | `references/flow-prompts/` (Flow) and `prompts/` (Claude) |
| Transcriptions, subtitles | `transcripts/` |
| Motion graphics | `projects/EPxx-slug/compositions/` |
| Thumbnails | `exports/EPxx/thumbnails/` |
| Project files | `projects/EPxx-slug/` |
| Intermediate renders | `projects/EPxx-slug/renders/` |
| Final videos | `exports/EPxx/` |
| YouTube metadata | `references/EPxx/EPxx_metadata.md` |
| Logs | `logs/` (setup), `references/flow-prompts/clip-log.csv` and `references/episode-log.csv` (production) |
| Temporary files | system temp or the project's cache folders; nothing important lives there |
| Reusable templates | `templates/` |

### Recommended improvements [Proposed, nothing applied]
1. **Archive old test material:** loose videos and transcripts in the root predate the structure. Move them to `b-rolls/` or delete them when no longer needed.
2. **Tidy `raw/`:** move any loose Flow file into its episode folder as an alternate (`EPxx_Sxx_alt2.mp4`), by hand; `raw/` is read-only for Claude.
3. **Version control:** run `.\scripts\setup-video-production.ps1 -InitGit` to create a repository with the provided `.gitignore` (it excludes tools, caches and large media). The framework (`scripts`, `prompts`, `templates`, `skills`, `tools`, `CLAUDE.md`, `enable-local-tools.ps1`) then moves between machines with `git clone`.
4. **Retire any older setup script or setup document** you may have; this guide and `scripts\` replace them. Keep them out of the repository (`.gitignore` already excludes `setup.ps1` and `.docx` files).
5. **Back up** `raw/`, `exports/`, `brand-kit/` and `references/` to a second drive or cloud storage; they cannot be rebuilt.
6. **Case:** your requested layout uses upper-case names (`PROJECTS`, `ASSETS`). Windows ignores case, so the existing lower-case `projects/` and `assets/` already satisfy it. Keep the existing names; renaming would break scripts.


## 1.4 Automated setup on a new Windows machine [Added]

`scripts/setup-video-production.ps1` sets up the whole environment. It is **idempotent**: it checks what exists, installs only what is missing, never overwrites a file, never deletes anything and never touches `raw/`, `exports/` or `projects/`. Verified on this machine: syntax valid in PowerShell 5.1 and 7, dry run changes nothing, a real repeat run on this existing environment reinstalled nothing and all 27 checks passed.

**What it does:** checks PowerShell, Windows version, architecture and disk space; creates missing folders; detects Python (optionally installs it); downloads and **checksum-verifies** portable Node.js 24 and FFmpeg into `.tools/`; runs `npm install` for HyperFrames; creates `.venv` and installs Whisper (CPU), yt-dlp and the Kokoro voice; makes Chrome available for rendering; links every skill into `.claude/skills/`; checks Claude Code and Git; creates the two log CSVs from templates if missing; runs `verify-environment.ps1`; writes `logs/setup-report-<time>.md` and a log file.

**New machine: step by step**
1. Get the framework files onto the machine: `git clone` your repository (see 1.3 improvement 3), or copy the folder without `.tools`, `.venv`, `node_modules`, `raw`, `exports` and `projects/*/renders`. The folder must contain `scripts`, `skills`, `tools`, `templates`, `prompts`, `CLAUDE.md`, `enable-local-tools.ps1`, `requirements.txt` and `package.json`.
2. Open PowerShell in that folder and run:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\scripts\setup-video-production.ps1 -InstallPython -InstallGit
   ```
3. Read the report in `logs/`. Do the **MANUAL** items (signing in to Claude Code is always manual).
4. Check: `.\scripts\verify-environment.ps1`.

| Situation | Command |
|---|---|
| First-time setup | `.\scripts\setup-video-production.ps1` |
| Preview only, change nothing | `.\scripts\setup-video-production.ps1 -DryRun` |
| Run against an existing installation | the same command; present items show OK and are skipped |
| Custom project location | `.\scripts\setup-video-production.ps1 -ProjectRoot D:\VideoProduction` |
| Install Python or Git with winget if missing | add `-InstallPython` and/or `-InstallGit` |
| Install the Claude Code CLI with winget | add `-InstallClaudeCode` (then open a new terminal, run `claude`, sign in) |
| Download the models now (about 1 GB) | add `-PrefetchModels` (otherwise they download on first use) |
| Create a Git repository and `.gitignore` | add `-InitGit` (nothing is committed) |
| Health check only | `.\scripts\verify-environment.ps1` (`-Json` for JSON) |
| Start an episode | `.\scripts\new-episode.ps1 -Episode EP02 -Title "Working title"` |

**Troubleshooting the setup**
- *Script blocked:* `Set-ExecutionPolicy -Scope Process Bypass` (this window only).
- *"Python not found":* re-run with `-InstallPython`, then open a **new** terminal and run the script again.
- *A download fails or a checksum mismatches:* nothing is installed; re-run. The log (`logs/setup-<time>.log`) has the exact error.
- *Disk space warning:* about 6 GB are needed for tools and models.
- *Everything looks installed but a tool is "not found":* run `. .\enable-local-tools.ps1` first; tools are not on the global PATH by design.

**Limits (stated honestly).** It cannot sign you in to Claude, Flow or YouTube. It does not install HeyGen, HyperFrames' optional skills (`npx hyperframes skills update` is your step) or whisper-cpp. On ARM64 Windows it uses the x64 FFmpeg build through emulation. The Whisper and Kokoro models download on first use unless you pass `-PrefetchModels`.

## 1.5 Skills documentation

### How skills work here
- **Project skills [Existing]** live in `skills/<name>/SKILL.md`. `.claude/skills/<name>` is a junction to each, which is where Claude Code looks. They load only from this workspace, not globally.
- **User-level skills [Existing]** (`hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`) live in `~\.claude\skills\`, installed from the HyperFrames repository on 2026-11-06 (skill version 0.9.19; the CLI is 0.9.46, so `npx hyperframes` may say two skills are out of date; updating is your step: `npx hyperframes skills update`).
- **Invoke** a skill by typing its name, for example `/yt-script write EP02 ...`, or just describe the job; Claude loads the matching skill from its description. Most `yt-*` skills end by asking *ship it, or change it?* and **never publish anything**.
- Python tools inside skills run with the workspace venv: `.\.venv\Scripts\python.exe .claude\skills\<skill>\<tool>.py`. Set `$env:PYTHONUTF8='1'` first for `swipe.py` (it reads files with the Windows default encoding and fails on emoji titles).
- **There is no dedicated skill** for FFmpeg editing, voiceover, or thumbnail/image generation. Those jobs are done by tools and prompts (`prompts/05`, `07`, `10`). Account-level skills in a Claude session (Word, PDF, Figma and similar) are not part of this workspace and are not reproduced by the setup script.
- **Considered and not adopted (2026-11-23):** (1) *graphify*, a knowledge-graph skill that lets Claude query a graph instead of re-reading files. Its savings come from large codebases; this workspace is about a hundred small files, and it adds a hook, a package install and extraction cost, so keep `CLAUDE.md` short instead (see "Token economy" in `CLAUDE.md`); revisit if the repository grows large. (2) Third-party *thumbnail skills*. The ones found generate images through paid external APIs and need your API key, which conflicts with the local, key-free design. Thumbnails stay local: frames from your video plus an HTML layout (`prompts/10`). If you later want AI-generated thumbnails, review a candidate's code and licence first. (3) Third-party *cinematography skills*. The best fit found (fal-ai-community/skills `cinematography`, MIT) is built around the `genmedia` command-line tool and the paid fal.ai API, which this workspace does not use, and the other candidates were Veo-version-specific or had no licence stated. The guide `references/flow-prompts/cinematography-guide.md` covers the same shot, angle, movement, lens and lighting vocabulary in your own files.

### Research and writing skills

**`yt-viral`** (project; read from `skills/yt-viral/SKILL.md`)
- **Purpose:** find what works in a niche by ranking videos by their multiple over each channel's own median views (a measure of the idea, not the channel size).
- **When:** stage 1, choosing an idea.
- **Inputs:** `collected.json` with at least 4 videos per channel: `[{"channel","title","views","url","duration"}]` (`tools\collect_viral_data.py` creates it from public listings; no login).
- **Outputs:** top outliers with multiples, the hook formula of each title (a judgement about the title, not proof of why it worked), the one structure they share, and what you could make this week.
- **Invoke:** `/yt-viral` or `$env:PYTHONUTF8='1'; .\.venv\Scripts\python.exe .claude\skills\yt-viral\swipe.py references\EP02\EP02_viral_data.json --min 2.0`
- **Dependencies:** Python venv; `yt-dlp` for collection.
- **Example:** "Use /yt-viral on references/EP02/EP02_viral_data.json and tell me which idea I could make this week."

**`yt-script`**
- **Purpose:** one idea into a script someone finishes: five hooks against 21 formulas, scored, then the script beat by beat with `[ON SCREEN: ...]`.
- **When:** stage 2.
- **Inputs:** the idea and `brand-kit/voice.md`.
- **Outputs:** top two hooks with scored panels, the script, runtime at 150 words per minute, the formula used.
- **Invoke:** `/yt-script` or `python hookscore.py hooks.txt` / `--hook "line"` (in `skills/yt-script/`).
- **Dependencies:** Python; `hooks.json` (21 formulas).
- **Note:** the scorer is built for advice-style hooks, so story hooks score low (EP01 scored 54, "weak"); read the panel as a guide.
- **Example:** "Use /yt-script to write EP02, 8 beats, 24 words each, US English."

**`yt-package`**
- **Purpose:** write and lint title and thumbnail text as one pairing (60 and 40 character cuts, no repeated words, three words maximum on the thumbnail).
- **When:** stages 10 and 11.
- **Inputs:** title candidates, thumbnail text. **Outputs:** ranked titles with issues, a thumbnail brief.
- **Invoke:** `/yt-package` or `python title.py --title "..." --thumb "THREE WORDS"` / `python title.py titles.txt`.
- **Example:** "Write ten titles for EP02, lint them, keep two with thumbnail briefs."
- **Thumbnail files:**
  - 1280×720 PNG, under 2 MB, saved in `exports/EPxx/thumbnails/`.
  - Make 3 to 4 options that differ clearly (words, image, colour), and check each at feed size (320 px).
  - Use only open-licence fonts from `assets/fonts/` (log any new font in `assets/attributions.md`). A thin dark outline plus a soft shadow reads more cleanly than a thick black outline.
  - At upload, set the main thumbnail, then run YouTube Studio "Test & compare" with the best 3 and let watch time pick the winner. Record the chosen style in `brand-kit/voice.md`.
  - **Test & compare steps (desktop Studio):**
    1. On the Details page, go to Thumbnail → **Test & compare**, add up to 3 images (the safest first) → **Done**.
    2. The test starts when the video is Public and runs for up to 2 weeks.
    3. YouTube judges by **watch time share** and applies the winner (Winner / Preferred / No preference; with no preference the first image stays).
    4. Don't edit the thumbnails or the title during the test.
    5. Record the result in the episode audit.
- **Shorts from a long episode** (`/yt-shorts`):
  1. Pick 2–3 self-contained 30–55 s moments from the transcript, and write a new first line plus a loop ending.
  2. Write 9:16 Flow prompts and generate the clips natively at 9:16, 8 s each. Never crop from 16:9.
  3. Narrate at a slightly faster speed than the long video, then time the words with Whisper (`--word_timestamps True`).
  4. Build at **1440×2560**: vertical motion graphics in a 1080×1920 viewBox, shown at 1440×2560.
     - Captions: 1–3 words, key words in an accent colour, at about 61% of the height.
     - Keep everything clear of the bottom 20% and the right-side buttons.
     - A 2 s hook box at the top.
  5. Do the final encode with metadata stripped, then check length, loudness and frames.
  6. At upload, set **Related video** to the long episode, mark Altered content, and post them 2–3 days apart after the long video. Short description: hook line, one source link, 3 hashtags; no credits (CC0 needs none).

**`yt-seo`** — description (the first two lines carry the search words), honest tags, the three queries the video should win. **When:** stage 11. **Invoke:** `/yt-seo write the description for EP02`. Most useful for evergreen long-form; for Shorts the feed matters more than search.

**`yt-plan`** — a weekly plan sized to your real hours (one anchor video, one cheap one, three Shorts cut from the anchor). **When:** stage 1 and after reviews. **Invoke:** `/yt-plan plan my next two weeks, I have 6 hours a week`.

**`yt-chapters`** — chapters from an `.srt`, validated against YouTube's rules (first at 00:00, at least three, each at least 10 seconds). **When:** long videos only. **Invoke:** `python chapters.py transcript.srt --target 8`, then retitle every line in 3 to 5 words.

**`yt-shorts`** — finds self-contained 20 to 55 second moments in a **long** video from its transcript and writes a new first line for each. It does not cut media; use `cut-shorts`. **Example:** "Use /yt-shorts on transcripts/EP10_voiceover.srt, then cut the top three with cut-shorts."

**`yt-edit`** — an edit decision list (dead air, filler, retakes) from a transcript: `python deadair.py transcript.srt [--floor 0.35 --json]`. For talking-head recordings; it does not touch media and is not useful for AI clips without speech.

### After publishing

**`yt-retention`** — reads a YouTube Studio retention CSV: hook leak (first 30 seconds), cliffs, slide. `python retention.py retention.csv --duration 60 --transcript transcripts/EP02_voiceover.srt`. Get the file from Studio > video > Analytics > Engagement > the retention chart > download. Names the single biggest leak.

**`yt-audit`** — audits a channel and ends in **one** fix (last ten titles, thumbnails at feed size, the first fifteen seconds, upload rhythm). Needs about ten published videos.

**`yt-comment`** — triages comments into questions, corrections, praise and bait, drafts short replies (under 30 words) in the channel voice and says which to pin. Nothing is posted.

### Watching and motion

**`watch`** (project; from github.com/bradautomates/claude-video v0.3.2, MIT; config in `.tools\home\.config\watch\.env`: local engine, no speech fallback)
- **Purpose:** let Claude "watch" a YouTube URL or a local video through frames and a timestamped transcript.
- **When:** quality-checking a clip or final video, or studying a reference video.
- **Inputs:** a URL or file, and a question. **Outputs:** a report with frame paths (Claude views them) and captions when YouTube has them.
- **Invoke:** `. .\enable-local-tools.ps1; watch "<url or file>" --question "..." [--detail transcript|efficient|balanced] [--max-frames N]`; check with `watch-setup --json`.
- **Limits:** a local file or a video without captions has **no transcript** here; run `whisper` on it separately. A URL download pulls a 480p copy and deletes it afterwards.
- **Example:** "Watch exports/EPxx/EPxx_final_v2_vertical_9x16.mp4 and tell me if any frame looks glitchy."

**`motion-design`** (project; LottieFiles, v1.0.0, MIT) — timing, easing, choreography and emotion-to-motion guidance written for UI animation. Use it when designing captions, titles and transitions; adapt its millisecond ranges to video. If it disagrees with the HyperFrames skills, HyperFrames' rules win for rendering.

### HyperFrames skills (user-level)

**`hyperframes`** — the contract and work loop for making video from HTML: timed elements (`class="clip"`, `data-start`, `data-duration`), one paused GSAP timeline per composition, safe areas, fonts, `npx hyperframes check`, `snapshot`, `preview`, `render`. **Read first for any HyperFrames work.** Example: "Add an end card to EP02's overlays scene, then check and snapshot it."
**`hyperframes-cli`** — the CLI by job (init, check, snapshot, timeline edits, preview, render, doctor). **`hyperframes-registry`** — about 450 ready-made blocks and components (`npx hyperframes catalog --query "<effect>" --json`, `npx hyperframes add <name>`; 447 counted on this machine: 71 transitions, 44 overlays, 18 caption styles). **`media-use`** — gets or makes media (`npx hyperframes media-use resolve --type <type> --intent "..." --project <dir>`): music, SFX, images, voiceover, transcripts, cutouts, grades. Many sources need a HeyGen sign-in; the local options are Kokoro voice and `media-treatment`. This workspace uses `sfx` and `speak` instead, so `media-use` is optional.

### Commands that enable-local-tools.ps1 provides [Existing]

| Command | Does | Example |
|---|---|---|
| `speak` | Local AI voice (Kokoro) | `speak "Line." --voice af_heart -o out.wav` (`speak --list` for voices) |
| `openfilm` | Timeline editor in the browser; work on a copy in `projects/EPxx-slug-openfilm/` (details: `skills/openfilm/SKILL.md`) | `openfilm open projects\EP02-slug-openfilm`, `openfilm film render --workers 1` |
| `earshot` | Make sound effects from words, offline (no speech or music) | `earshot sounds`, `earshot make "a deep whoosh" -o assets\sfx\whoosh_01.wav` |
| `sfx` | Search/download CC0 SFX and music (Openverse) | `sfx search whoosh`, `sfx get 1`, `sfx search chill --music` |
| `export-formats` | One master to 16:9 (1440p by default, lanczos + light `cas` sharpening; `--youtube-res 1080` or `2160`, `--sharpen 0` to turn it off), 9:16 (1440x2560 by default, `--vertical-res 1920` for 1080x1920) and 4:5 with loudness matched. Strips all tool/encoder metadata from every output. | `export-formats master.mp4 --out-dir exports\EP02 --name EP02_final` |
| `cut-shorts` | Cut vertical Shorts from a long video | `cut-shorts long.mp4 --clips "01:10-01:55@left" --srt full.srt` |
| `watch`, `watch-setup` | The `watch` skill and its status | see above |
| `yt-dlp` | yt-dlp with the local Node as JS runtime | `yt-dlp --version` |
| `whisper`, `ffmpeg`, `ffprobe`, `node`, `npx` | on PATH after activate | `whisper clip.wav --model small --language en` |


## 1.6 Configuration and customization

### Where settings live (audited)

| Location | Level | What is there now | Reusable on another machine? |
|---|---|---|---|
| `CLAUDE.md` | project | Workspace map, tools, rules, editing preferences | **Yes** (copy it) |
| `skills/` and `.claude/skills/` | project | 13 skills; the second folder holds junctions | `skills/` yes; links are rebuilt by setup |
| `enable-local-tools.ps1`, `enable-local-tools.cmd`, `requirements.txt`, `package.json` | project | Tool paths, helper commands, pinned packages | **Yes** |
| `.claude/settings.json`, `.mcp.json`, `.claude/agents`, `commands`, `hooks` | project | **None exist.** No MCP servers, hooks, custom agents or commands are configured | n/a |
| `~\.claude\settings.json` | user | One setting (`agentPushNotifEnabled`); no environment variables, permissions or hooks | Machine preference only |
| `~\.claude\skills\` | user | The 4 HyperFrames skills | Rebuild with `npx hyperframes skills update` |
| `~\.claude.json`, `~\.claude\.credentials.json` | user | Account, sign-in and app state | **No. Never copy, share or commit.** |
| `.tools\home\.config\watch\.env` | project-local | Settings of the `watch` skill (engine local, no key) | Recreated by `watch-setup` |
| `projects\EPxx-slug\hyperframes.json`, `meta.json` | project | HyperFrames project settings | Per project |

### Add or remove a skill
```powershell
# Add: put the skill folder (it must contain SKILL.md) in skills\NAME, then
.\scripts\setup-video-production.ps1        # creates .claude\skills\NAME as a link
# (or by hand)  New-Item -ItemType Junction -Path .claude\skills\NAME -Target skills\NAME

# Remove: delete only the link, never the folder
cmd /c rmdir ".claude\skills\NAME"
```
Skills load when a session starts, so open a new Claude Code session afterwards. Read an unfamiliar skill's `SKILL.md` and scan its scripts before installing it.

### Configure a new tool
1. Install it inside the project (`.tools\` for a portable program, `.venv` via `requirements.txt` for Python, `package.json` for npm).
2. Add a helper function to `enable-local-tools.ps1` (and a `doskey` line to `enable-local-tools.cmd` if you use cmd).
3. Add a check to `scripts\verify-environment.ps1` so a broken install is caught.
4. Add it to the **Tools** list in `CLAUDE.md` so Claude knows it exists.

### API keys and secrets
No API key is required by the current workflow. If you add one (for example Gemini for the `watch` skill, or a HeyGen sign-in for `media-use`):
- Set it as a user environment variable from **your own** terminal: `[Environment]::SetEnvironmentVariable('GEMINI_API_KEY','<key>','User')`, or use the tool's own sign-in command (`npx hyperframes auth status` shows HeyGen state). Never type a key into Claude's chat.
- Never put keys in `CLAUDE.md`, prompts, scripts, `references/` or a repository. `templates/gitignore.template` excludes `.env` and `*.key`.
- Document the *name* of the variable, not its value.

### Change resolution, frame rate and aspect ratio

| What | Where |
|---|---|
| Generated clip ratio and length | Flow: Orientation (vertical or horizontal) and generation length (4, 6 or 8 seconds) in the generation settings at the bottom of the prompt box |
| Composition size and frame rate | root element of `projects\EPxx\index.html`: `data-width`, `data-height`, `data-fps` (EP01: 1080, 1920, 24). If a per-episode build script generates `index.html` (the sample project has `build_ep01.py`), change `W`, `H` and `data-fps` there and copy the script for a new episode |
| Render frame rate and quality | `npx hyperframes render --fps 24 --quality draft|looks|delivery` (default `looks`) |
| Export sizes and caption placement | `TARGETS` in `tools\export_formats.py` (vertical 1080x1920, youtube 1920x1080, feed 1080x1350); `--crf 20` sets quality |
| Short-clip size | constants `W, H` in `tools\cut_shorts.py` |

Keep one frame rate per project: Flow clips are 24 fps, so the project uses 24. Mixing rates causes judder.

### Voiceover and transcription settings
- **Voice:** `speak "text" --voice af_heart --speed 1.0` (`--lang` is auto-detected from the voice prefix). `af_`/`am_` voices are American English, `bf_`/`bm_` British; list them with `speak --list`. The channel voice is fixed in `brand-kit/voice.md`.
- **Model location:** `.tools\cache\hyperframes\tts` (about 340 MB, set by the `speak` command).
- **Whisper:** `whisper <file> --model small --language en --fp16 False` (`--word_timestamps True` for word timings; models `tiny`, `base`, `small`, `medium`, `large`; models cache in `.tools\cache\whisper`). `npx hyperframes transcribe` is a different engine (whisper-cpp or Parakeet) that is **not installed** here and not used by this workflow.

### Modify prompts and templates
New channel or new character? The channel-specific files (`brand-kit/voice.md`, `references/flow-prompts/style-bible.md`, the character lines in `CLAUDE.md`) ship as templates with `[FILL IN]` placeholders. `new-channel-setup.md` lists each one and what to put in it.

- `prompts\*.md`: edit the text; placeholders are `{EPISODE}`, `{SLUG}`, `{N}` and similar. Keep each prompt's "verify first" line.
- `templates\episode-brief.template.md` and the two CSV headers: change the template, not an episode's copy. `new-episode.ps1` fills `{{EPISODE}}`, `{{TITLE}}`, `{{SLUG}}`, `{{DATE}}`.
- `references\flow-prompts\style-bible.md` (look, characters, things to avoid) and `prompt-template.md` (fields of a Flow prompt).
- `CLAUDE.md` ends with **How I like my videos edited**; several lines are still "not set" (pacing, caption style, intro/outro, colour grade, export settings). Fill them in so Claude follows your taste.

## 1.7 Troubleshooting

Only problems that apply to this environment. Run `.\scripts\verify-environment.ps1` first; it names the failing item.

| Problem | How to check | Fix |
|---|---|---|
| `ffmpeg`, `whisper`, `sfx` "not recognized", or Node shows v10 | `node --version` prints v10.15.1 | Run `. .\enable-local-tools.ps1` in that terminal. Tools are deliberately not on the global PATH, and every Claude command must start with `. .\enable-local-tools.ps1;` |
| PowerShell refuses to run a script | error mentions execution policy | `Set-ExecutionPolicy -Scope Process Bypass` (this window only) |
| `claude` not found | `Get-Command claude` | Expected if you use the desktop app. For the CLI: `winget install Anthropic.ClaudeCode`, open a new terminal, `claude --version`, `claude doctor` |
| HyperFrames says FFmpeg is missing | `npx hyperframes doctor` | It ignores plain PATH entries; `enable-local-tools.ps1` sets `HYPERFRAMES_FFMPEG_PATH` and `HYPERFRAMES_FFPROBE_PATH`. Activate first |
| Render fails, hangs or runs out of memory | free memory below 2 GB | Close other apps; render with `--workers 1`; try `--quality draft` to test |
| "Chrome not found" at render | `npx hyperframes doctor` | `npx hyperframes browser ensure` |
| Preview port busy or stale | `npx hyperframes preview --status` | `npx hyperframes preview "<project dir>" --stop`, then start again |
| `speak`: "kokoro-onnx not installed" | `speak --list` | Activate first (it sets `HYPERFRAMES_PYTHON`); then `.\.venv\Scripts\python.exe -m pip install kokoro-onnx soundfile` |
| `speak` re-downloads the model | `.tools\cache\hyperframes\tts` is empty | Use the `speak` helper (not `npx hyperframes tts` directly); it keeps the model in the workspace |
| Whisper: `No module named whisper` | wrong Python | Use the venv: activate, or `.\.venv\Scripts\python.exe -m whisper` |
| Whisper is very slow | CPU only | Use `--model base` for drafts; `small` for finals |
| Whisper invents words over silence ("Thank you.", repeats) | cues on silent parts | Check with `ffmpeg -i f -af silencedetect=noise=-45dB:d=0.7 -f null -`; delete those cues |
| Subtitle timing off | SRT vs audio length | Re-run with `--word_timestamps True`; compare the last cue time with `ffprobe` duration. For narrated Flow videos, captions can be timed from word timestamps by a per-episode build script (see the sample `build_ep01.py`) |
| FFmpeg cannot open the subtitles file | path with spaces or `:` | Run from the folder holding a short-named file (`subs.srt`); `export-formats` and `cut-shorts` already do this |
| Wrong video size or ratio | `ffprobe -v error -show_entries stream=width,height -of csv=p=0 file.mp4` | Flow: set Orientation vertical before generating; exports: `export-formats --fit blur|crop`; never crop 9:16 from 16:9 for new episodes |
| Audio out of sync or voice starts late | compare clip and voice timings | Narration for shot N starts about 0.4 s after the shot; every clip is 7.93 s in EP01. Check `data-start` values and that all clips share one fps |
| Missing assets in a render | `check` or `Test-Path` | Asset paths in compositions are relative (`assets/...`); clips must be copied into `projects\EPxx\assets\clips` |
| `yt-dlp` warns "No supported JavaScript runtime" or fails with 403 | message text | Use the `yt-dlp` helper from activate (passes the local Node); `.\.venv\Scripts\python.exe -m pip install -U yt-dlp` |
| `swipe.py` crashes with a decode error | `UnicodeDecodeError` | `$env:PYTHONUTF8='1'` before running it |
| `python -c "..."` fails in Windows PowerShell 5.1 | `SyntaxError` | PowerShell 5.1 strips double quotes inside arguments: use single quotes inside the Python code, or write a `.py` file |
| `export-formats` cannot write the output | relative `--out-dir` | Fixed on 2026-11-18 (the path is resolved); if you see it on an old copy, pass an absolute path |
| A Flow clip is glitchy, wrong ratio or has garbled text | contact sheet (prompt 04) | Regenerate as `EPxx_Sxx_alt2.mp4`; change one thing in the prompt and log it |
| An external API step fails | none are configured | The workflow is local; for `watch` with a Gemini key or `media-use` with HeyGen, run `watch-setup --json` or `npx hyperframes auth status` and follow the message |


---

# Part 2: End-to-end workflow

Follow these 12 stages in order for every video. Each stage names the skill or tool, the instruction to give Claude Code (the full text is in `prompts/`), the inputs, where the outputs go, and what to check before moving on. `EPxx` is the episode id, `slug` a short folder name. Start an episode with:

```powershell
.\scripts\new-episode.ps1 -Episode EP02 -Title "Working title" -Slug my-topic
```
(creates `raw\EP02`, `projects\EP02-my-topic`, `exports\EP02\thumbnails`, `references\EP02\EP02_brief.md` and a row in `references\episode-log.csv`).

```mermaid
flowchart LR
  S1["1 Idea"] --> S2["2 Script"] --> S3["3 Scenes and prompts"] --> S4["4 Flow clips"] --> S5["5 Voice"] --> S6["6 Whisper"]
  S6 --> S7["7 Music and SFX"] --> S8["8 Edit"] --> S9["9 Quality check"] --> S10["10 Thumbnail"] --> S11["11 Metadata"] --> S12["12 Publish"]
```

## Stage 1: Video idea and research
- **Do:** choose a niche angle, study what already works, define one viewer, decide how yours differs, set the objective (for example "test a cold-open hook").
- **Skill/tool:** `/yt-viral`, `/yt-plan`, `tools\collect_viral_data.py`. **Prompt:** `prompts/01-video-idea-research.md`.
- **Inputs:** niche and a few search phrases; `brand-kit/voice.md`.
- **Outputs:** `references/EPxx/EPxx_viral_data.json`, `references/EPxx/EPxx_research.md` (audience, angle, objective, 3 ranked ideas).
- **Check:** the sample size is stated; the idea is original, not a rewrite of one competitor video; competition and policy risk are named.

## Stage 2: Content and script
- **Do:** write the concept, five hooks (keep the best two), the story as beats (one per shot, 8 seconds each), a turn by beat 2, the payoff, one closing ask; add `[ON SCREEN: ...]` for every beat and the transition style (dip-to-dark cuts).
- **Skill/tool:** `/yt-script` (`hookscore.py`). **Prompt:** `prompts/02-script-generation.md`.
- **Inputs:** the chosen idea, `voice.md` (narrator rules, 24 words per beat).
- **Outputs:** `references/EPxx/EPxx_script.md` (hooks with scores, narration, runtime).
- **Check:** every line fits its shot; the hook is in the first 2 seconds; nothing claims to be real; end with a cliffhanger or "part two" only if you will make it.

## Stage 3: Scene breakdown and prompts
- **Do:** convert the script into a shot table, then write one Flow prompt per shot.
- **Skill/tool:** none; files in `references/flow-prompts/`. **Prompts:** `prompts/03-scene-breakdown.md`, `prompts/04-ai-video-generation-prompts.md`.
- **Inputs:** approved script, `image-video-rules.md` (read first), `style-bible.md`, `prompt-template.md`, `cinematography-guide.md` (camera angles, shot sizes and movements for the `CAMERA:` line).
- **Outputs:** shot table in `references/EPxx/EPxx_brief.md`; `references/EPxx/EPxx_prompts.md`; one `pending` row per shot in `clip-log.csv`.
- **Consistency rules:**
  - **Characters:** create reference images once (Flow image generation: front, three-quarter and face views), name them (`@[name]_front` ...), keep copies in `assets/images/`, attach up to three per prompt (Flow's limit for reference images), and define the character in the prompt only by those references; the full text description stays in `style-bible.md` as a fallback.
  - **Style:** copy the STYLE line word for word into every prompt (look, light, vertical 9:16). Same location, props and time of day wording across shots.
  - **Camera, light, composition:** every prompt states shot size and movement, the lighting, and one action.
  - **Avoid:** readable text in the picture (AI garbles it; add words as overlays) and faces in crowds (use silhouettes).
- **Check:** shot count equals beat count; file names follow `EPxx_Sxx.mp4`.

## Stage 4: AI video generation (Google Flow, manual)
- **Do:** in Flow set Orientation to vertical, length 8 seconds, 2 to 4 outputs; attach the reference images; paste one prompt block at a time; pick the best output.
- **Skill/tool:** none (Flow is not automated). Claude helps validate afterwards.
- **Outputs:** `raw/EPxx/EPxx_S01.mp4 ... S{N}` (chosen), alternates `EPxx_S01_alt2.mp4`; the model used written in `clip-log.csv`.
- **Validate (ask Claude, prompts/04):** every clip is 1080x1920 with the same frame rate and length, and looks consistent. A quick manual check:
  ```powershell
  . .\enable-local-tools.ps1
  Get-ChildItem raw\EP02\EP02_S*.mp4 | ForEach-Object { "{0}: {1}" -f $_.Name, ((ffprobe -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate:format=duration -of csv=p=0 $_.FullName) -join ' ') }
  ```
- **Regenerate** a clip with warped faces or hands, garbled text, flicker or a changed character; change one thing in the prompt, save as `_alt2`, log it. Keep every original.
- **Check:** all verdicts in `clip-log.csv` are `keep`.

## Stage 5: Voiceover generation
- **Do:** produce one narration file per beat.
- **Skill/tool:** `speak` (Kokoro, local) or your own recording; `whisper` to verify. `/media-use` is optional (HeyGen voices need a sign-in). **Prompt:** `prompts/05-voiceover-generation.md`.
- **Approach A, AI voice:** run `speak "<line>" --voice af_heart -o projects\EPxx-slug\assets\voice\b01.wav` for each beat. Voice selection: the one American voice in `voice.md`; never change it between episodes. Pacing: 24 words per 8-second shot at normal speed (about 200 words a minute); shorten the text instead of speeding up. Pronunciation: numbers spelled out, no all-caps, respell odd names, then check by ear and with Whisper. Emotion: Kokoro offers no emotion control, so delivery comes from word choice and punctuation; for more expression use approach B.
- **Approach B, recorded or imported:** keep the original untouched, work on a copy in `assets/voice/`, check sample rate and duration with `ffprobe`, split per beat at the script's pauses (Whisper word timestamps), reduce noise only if needed, keep levels consistent.
- **Audio quality:** mono WAV, no clipping, consistent distance and level; file names `b01.wav ... bNN.wav`.
- **Align narration with scenes:** beat N starts about 0.4 s after shot N begins; Whisper word times set the caption timing (an optional per-episode build script can do this).
- **Check:** Whisper's text matches the script; no file is longer than its shot.

## Stage 6: Transcription with Whisper
- **When:** to verify an AI or recorded voice and time captions; to subtitle or chapter a long video; to analyse a caption-less reference. Not needed for silent clips.
- **Commands:**
  ```powershell
  . .\enable-local-tools.ps1
  whisper "projects\EP02-my-topic\assets\voice\b01.wav" --model small --language en --fp16 False --word_timestamps True --output_dir "projects\EP02-my-topic\assets\voice\whisper" --output_format json
  whisper "voiceover.wav" --model small --language en --fp16 False --output_dir transcripts --output_format all
  ```
- **Formats:** `txt`, `vtt`, `srt`, `tsv`, `json`, or `all`. **Subtitles:** SRT or VTT in `transcripts/EPxx_<name>.srt/.vtt`. **Prompt:** `prompts/06-whisper-transcription.md`.
- **Verify timestamps and fix errors:** compare cue times with the audio length (`ffprobe`), look for cues over silence (Whisper invents text there), compare names and numbers with the script, and correct a **copy** (`.edited.srt`).
- **Check:** subtitle text corrected; timing verified; original kept.

## Stage 7: Background music and sound effects
- **Do:** pick one calm CC0 track and a few meaningful SFX; set levels; check loudness.
- **Skill/tool:** `sfx`, FFmpeg. **Prompt:** `prompts/09-audio-mixing.md`.
  ```powershell
  . .\enable-local-tools.ps1; sfx search "soft hopeful" --music; sfx get 1 --music
  . .\enable-local-tools.ps1; sfx search whoosh; sfx get 1
  ```
- **Select music:** match the mood in `voice.md`; at least as long as the video; no vocals under narration.
- **SFX:** only on visible actions (start whoosh, door unlocking), never on every cut. Take the times from the shot table.
- **Balance (values used in EP01, adjust by measurement):** narration 1.2, clip ambience 0.4, music 0.12 with a 2 s fade-in and 4 s fade-out, whoosh 0.6. Music should sit well below the voice.
- **Avoid clipping:** peaks below -1 dBFS; the exports are normalised to -14 LUFS by `export-formats`.
- **Licensing:** CC0 or public domain only (the `sfx` tool enforces it); record every file in `assets/attributions.md`. TikTok/Instagram in-app music can only be added inside those apps.
- **Check:** `ffmpeg -hide_banner -nostats -i <export> -vn -af ebur128=peak=true -f null -` shows about -14 LUFS and a peak below -1 dBFS; the voice is clearly audible.

## Stage 8: Editing and composition
- **Do:** Claude builds a HyperFrames project from the approved clips and renders a master; FFmpeg handles joining, audio checks and platform exports.
- **Skill/tool:** `/hyperframes` (read first), `/hyperframes-registry`, `/motion-design`; `export-formats`. **Prompts:** `prompts/07-video-editing.md`, `prompts/08-motion-graphics.md`.
- **How Claude orchestrates:** (1) copies the clips into `projects/EPxx-slug/assets/clips/` (never moves `raw/`); (2) places them back to back in script order; (3) adds voice, music and SFX as separate audio elements; (4) writes captions and overlays as scene files in `compositions/`; (5) runs `npx hyperframes check` and `snapshot` and looks at frames; (6) shows the preview and waits for your OK; (7) renders with `--workers 1`; (8) exports with `export-formats`.
- **Covers:** clip sequencing; transitions (dip-to-dark at cuts, no crossfade between different worlds); trimming (`data-media-start`, `data-duration`); speed changes (`data-playback-rate`, only if asked); text overlays and word-by-word captions inside the safe area; animated elements (badge, end card); music and voice sync; SFX; colour consistency (use `npx hyperframes media-treatment`, never CSS filters on footage); final render.
- **Keep the story:** never reorder or trim away an action to fix pacing without asking; check the frames at every cut.
- **Quick join without graphics:** ask Claude, "Join the approved clips in `raw/EPxx` in order, add the narration and music, and export a 1080x1920 MP4 with FFmpeg" (then check as in stage 9).
- **Output:** `projects/EPxx-slug/renders/EPxx_master.mp4`; exports in `exports/EPxx/`.

## Stage 9: Quality assurance
Run `prompts/12-video-quality-check.md` on every export; it writes `references/EPxx/EPxx_qc.md`.

| Check | Standard | How |
|---|---|---|
| Scene sequence, continuity | shots in script order, same character look | contact sheet of every shot start |
| Visual consistency | no jumps in style or colour | same sheet |
| Audio sync, voice clarity | captions match speech; voice above music | Whisper on the export's audio; `volumedetect` on short segments |
| Subtitle accuracy | text and timing correct, inside the safe area | frames at several caption moments |
| Aspect ratio, resolution, frame rate | vertical 1080x1920 (youtube 1920x1080, feed 1080x1350), 24 fps | `ffprobe` |
| Black frames or gaps | none beyond the planned 0.125 s dips | `ffmpeg -i f -vf blackdetect=d=0.1:pix_th=0.10 -an -f null -` |
| Clipping, loudness | about -14 LUFS, peak below -1 dBFS | `ebur128=peak=true` |
| Rendering artifacts | none | view frames |
| Beginning and end | hook on frame 0; clean ending, no black last frame | first and last frames |

## Stage 10: Thumbnail generation
- **Do:** choose a concept (one clear subject, strong contrast), pick the best frame, lay out a few big words, test at small size.
- **Skill/tool:** `/yt-package` for the text pair; FFmpeg to extract frames; the HyperFrames Chrome renders an HTML layout to an image. There is **no AI image tool** in this workspace; use Flow's image tool if you need a new picture. **Prompt:** `prompts/10-thumbnail-generation.md`.
- **Principles:** at most 3 words, different from the title; text at least 20% of the height with a thick outline; text on a dark or blurred side, subject on the other; an expressive face or character; the same fonts and accent color as the video; a small "AI STORY" tag; never promise what the video does not show.
- **Size and format:** 1280x720 JPG under 2 MB for YouTube (check Studio's current limit); a 1080x1920 cover for vertical platforms with text inside x 120 to 780 and y 288 to 1248.
- **Outputs:** `exports/EPxx/thumbnails/EPxx_thumb_16x9.jpg`, `EPxx_thumb_9x16.jpg`; text recorded in `references/episode-log.csv`.
- **Check:** at 320 px wide the words are still readable; title and thumbnail text are a pair (no "duplicate" in `title.py`).

## Stage 11: YouTube title, description and metadata
- **Do:** write titles, description, tags, hashtags, chapters (long-form), a pinned comment and the AI-disclosure answers.
- **Skill/tool:** `/yt-package`, `/yt-seo`, `/yt-chapters`. **Prompt:** `prompts/11-youtube-seo-metadata.md`. **Output:** `references/EPxx/EPxx_metadata.md`.
- **Example shape (placeholders, fill in for your video):**
  - Title: *[curiosity or promise, 60 characters or fewer]*, paired with thumbnail text of 2 to 4 words.
  - Description, first two lines: "[One sentence with the search words and the payoff.] [Disclosure: visuals and narration are AI-generated.]"
  - Hashtags: `#[niche] #[format] #AIGenerated`. Pinned comment: a question about what happens next or what the viewer would do.
- **Optimize without misleading:** the title, thumbnail and the first 5 seconds must agree; use words a viewer would search; tags are only for spelling variants (a wall of tags or unrelated hashtags is against YouTube's terms); no fake urgency.
- **Check:** title 60 characters or fewer; first two description lines carry the search words; disclosure answered (see 3.7).

## Stage 12: Final publication
- **File naming:** `EPxx_final_vertical_9x16.mp4` (a new version adds `_v2`, `_v3`); keep older versions until you are sure.
- **Export settings:** H.264 video at CRF 20, AAC 192 kbps audio, 24 fps, `+faststart`, loudness -14 LUFS (all done by `export-formats`).
- **Metadata validation:** title, description, thumbnail, hashtags and disclosure match `references/EPxx/EPxx_metadata.md`; the QC report is all PASS.
- **Upload preparation:** the video, thumbnail and text ready; for Shorts check the current maximum length in YouTube's help; one native upload per platform (do not repost a file carrying another app's watermark).
- **YouTube publishing checklist (manual in Studio):** upload the vertical file; add title, description, thumbnail; answer "Altered or synthetic content" (Attributes > AI use) truthfully; set audience; choose visibility; publish. On TikTok turn on the AI-generated content label; on Instagram/Facebook use the AI label option.
- **Copyright and disclosure:** CC0 audio only; no third-party footage; check Flow's terms and watermark rules for your plan; keep the AI label on every post (3.7).
- **Keep for later revisions:** do not delete `raw/`, `projects/EPxx-slug/`, `references/EPxx/EPxx_*` or `exports/`; back them up. Caches in the project can be deleted.
- **Automation:** **none is configured.** Publishing is manual. A YouTube API upload would need Google OAuth credentials that are not set up here.
- **Record:** update `references/episode-log.csv` (platforms posted, date, status).


---

# Part 3: Reach optimization framework

**No technique can guarantee virality.** What you can do is improve the measurable factors that decide whether a platform keeps showing a video to more people, and learn from each result. Judge every video against **your own earlier videos**, not against outside benchmarks. A pattern that rests on fewer than five videos is a hunch, not a finding.

## 3.1 Before production

| Factor | What to do | How to measure |
|---|---|---|
| **Topic demand** | Look for outliers in the niche: videos far above their own channel's typical views | `/yt-viral` multiples (prompts/01); outliers rest on small samples, say so |
| **Audience intent** | Decide what the viewer wants at that moment (a story, an answer, a feeling) and deliver exactly that | One sentence in `references/EPxx/EPxx_research.md` |
| **Competition** | Collect public data from 6 to 10 channels; note how crowded the genre is and what they all repeat | `tools\collect_viral_data.py` |
| **Differentiation** | Own character, world and angle; not a retelling of a competitor video | Research file: "how mine differs" |
| **Curiosity** | A question the viewer cannot close in the first 2 seconds | Hook scoring plus your own judgement |
| **Emotional appeal** | One clear emotion per video (justice, tenderness, dread) | Script notes |
| **Originality** | Vary structure between episodes; do not stamp one template (see 3.7) | Compare the last 5 scripts |
| **Targeting** | One viewer, one language and idiom (US English) | `brand-kit/voice.md` |

*Example from EP01's research:* in 112 videos from six AI-story channels, 55% reached 10,000 views, 19% reached 100,000 and 1.8% reached 1,000,000, but the sample came from channels that already surfaced in search, so those numbers are a **ceiling for a new channel, not a forecast**. Channel medians ranged from 75 to 95,000 views.

## 3.2 Script optimization
- **Opening hook:** the first 2 seconds must show or ask something. Write five hooks, score them (`hookscore.py`), keep two. Story hooks score low on that tool by design, so also ask which one opens the strongest question.
- **No unnecessary introductions:** no channel intro, no "before we start". Start inside the story.
- **Default intro/outro (used until you set your own in `CLAUDE.md`):** no logo sting before the hook; the channel or episode title card overlays a shot once the hook has landed (about 0:30; Part 1 starts by 0:40); the outro is a short end-screen card of 5–20 s (logo, one "watch next" frame, a subscribe circle) that YouTube's end-screen elements sit on, with one spoken closing line at most.
- **Curiosity gaps:** open a question in beat 1 and answer it at the payoff, not before.
- **Story progression:** a turn by beat 2, rising stakes, the payoff in the last third, one memorable closing line.
- **Pattern interrupts:** change picture or sound at every beat; a new place or an unexpected action. Do not let two beats feel the same.
- **Emotional engagement:** concrete details (a coffee spilled, a sticky note) beat adjectives.
- **Pacing:** 24 words or fewer per 8-second beat; cut anything that does not move the story.
- **Ending and call to action:** one ask ("Follow for part two"), and only promise a sequel you will make.
- **[Proposed] A/B test of the opening:** make a cold-open version that shows the most tense shot in the first 2 seconds, post the two versions on different days, and compare the viewed-versus-swiped-away rate.

## 3.3 Visual optimization
- **Opening visual:** frame 0 already carries the hook (the first frame is also the thumbnail in some feeds).
- **Consistent visual storytelling:** reference images and one STYLE line across all shots.
- **Scene duration:** the HyperFrames vertical guidance recommends faster pacing for vertical video: shots of 1 to 2 seconds and a new beat every 2 to 4 seconds. EP01 uses 8-second shots, which is slower. **[Proposed]** cut each Flow clip into two or three moments or add punch-ins, and compare retention.
- **Camera movement:** alternate close-ups and wide shots; keep a slow push-in or tracking move inside each shot.
- **Visual variety:** vary locations and compositions between shots and episodes; repeating the same framing makes AI videos feel generated.
- **Motion graphics:** use them for meaning (captions that follow the voice, an end card), not as decoration; avoid looping pulses.
- **Transitions:** dip-to-dark at story cuts; no effect that has no cause on screen.
- **Avoid repetitive AI scenes:** if two shots look alike, change the angle, light or action, or merge them.

## 3.4 Audio optimization
- **Clear narration:** verify every line with Whisper; spell out numbers; one consistent voice.
- **Appropriate voice:** match the audience in `voice.md` (US English, calm and warm for these stories).
- **Sound effects:** short and tied to a visible action; they can carry a moment when the viewer watches muted-then-unmutes.
- **Background music:** well below the voice; fade in and out.
- **Consistent levels:** every export about -14 LUFS with peaks below -1 dBFS (prompts/09).
- Many people watch muted: captions must tell the story alone.

## 3.5 YouTube metrics and what they mean

| Metric | Shorts | Long-form | Where |
|---|---|---|---|
| **Viewed vs swiped away** | **Primary.** Share of viewers who stayed versus swiped (YouTube's Shorts report) | n/a | Studio > Analytics > Content > Shorts |
| **Click-through rate (CTR)** | Less relevant (Shorts are swiped through a feed) | **Primary** for browse and search | Studio > Analytics > Reach |
| **Audience retention** | Completion and where viewers leave | Curve across the whole video | Engagement > retention chart |
| **First 30 seconds retention** | n/a | **Critical**: under about a quarter lost is healthy (`yt-retention` rule of thumb) | retention chart |
| **Average view duration** | High relative to length is good (loops count) | **Primary** with CTR | Engagement |
| **Viewer satisfaction** | Likes, shares, comments, "not interested" feedback | same | Engagement, comments |
| **Returning viewers** | Shows a recurring audience | **Important** for a channel | Audience tab |
| **Engagement** | Shares and comments help distribution | Comments, likes, shares | Engagement |
| **Thumbnail and title tests** | Cover frame only | Use Studio's thumbnail testing if available to your channel; change one thing at a time | Studio |

Official definitions: [Understand your YouTube content performance](https://support.google.com/youtube/answer/12220281).

## 3.6 Post-publication improvement
1. **Export** the data (you do this; Claude cannot log in): the retention CSV, viewed-vs-swiped percentages, impressions, CTR, average view duration, subscribers gained.
2. **Review** with `prompts/13-youtube-analytics-review.md`: the hook leak, cliffs and slide (`yt-retention`), which scenes held viewers, and the packaging results.
3. **Compare thumbnails and titles** only if you tested variants; otherwise compare against your own previous videos.
4. **Find repeatable patterns** across all episodes in `references/episode-log.csv` (hook type, length, topic, voice, upload time) and note how many videos each pattern rests on.
5. **Apply** exactly one or two changes to the next episode.

Prompt to give Claude Code after you have the data:
```text
Review the performance of EP02. The data is in references/EP02/EP02_analytics/ (retention.csv, shorts.md). Use the yt-retention skill to find the hook leak, the cliffs (with what was said or shown there) and the slide. Compare viewed vs swiped away and average view duration with my other episodes in references/episode-log.csv, not with outside benchmarks. Say how many videos each pattern rests on. Give me the ONE biggest fix, three things to keep, and a concrete brief for EP03. Never invent a number; ask me for missing data.
```

## 3.7 Copyright and monetization safeguards

Always check the live policy pages; they change. Sources fetched on 2026-11-18:
[Disclosing altered or synthetic content](https://support.google.com/youtube/answer/14328491), [YouTube channel monetization policies](https://support.google.com/youtube/answer/1311392), [YouTube Partner Program eligibility](https://support.google.com/youtube/answer/72851).

| Topic | Practical rule for this workflow |
|---|---|
| **Copyrighted music** | Use only CC0/public-domain audio (the `sfx` tool enforces it; every file is logged in `assets/attributions.md`). Content ID can still match re-uploaded versions of public-domain music, so keep the attribution log as proof of source. |
| **Third-party footage** | Do not use it. Every clip is generated or filmed by you. |
| **AI-generated content** | Allowed, but disclose where required (below). The Flow clips carry embedded Content Credentials that label them AI-generated (the editing/re-encode removes that metadata from the exports) and Google's invisible SynthID mark, which cannot be removed and which we do not try to remove. |
| **Commercial usage rights** | Read your Flow plan's terms (commercial use, watermark rules). This was **not** verified here. |
| **Reused content** | YouTube's policy targets content copied or repurposed without meaningful original commentary, changes or value. Your own generated story is not reused content, but compilations of other people's clips would be. |
| **Repetitive or mass-produced content** | YouTube's page (renamed "inauthentic content" on July 15, 2025) lists "image slideshows, templated storylines, or scrolling text with little narrative, commentary, or educational value" as not eligible for monetization, judged at **channel level**. Using the same intro and outro is allowed if most of each video differs. **For you this means:** do not stamp one story template repeatedly; vary structure, setting, stakes and ending between episodes. |
| **Meaningful human creative contribution** | Make yours visible and real: you write the story, direct each shot, choose and edit the voice, design the motion graphics and captions, and curate the best takes. Say what you contributed in your own notes so a reviewer's question has an answer. |
| **Synthetic-content disclosure** | YouTube requires disclosure for realistic AI-generated or altered content (for example realistic scenes that did not happen). Clearly fantastical or animated content may not need it, and disclosure does not limit audience or monetization eligibility. **When unsure, disclose** (during upload in Studio: Attributes > AI use). Also use the AI label on TikTok and Instagram/Facebook. Disclose an AI voice. |
| **YPP eligibility** | Per YouTube's page: 1,000 subscribers plus either 4,000 qualified watch hours from public long-form videos in the last 12 months, or 10 million qualified Shorts views in the last 90 days. |

**Never** use artificial engagement, fake views or comments, misleading titles or thumbnails, or tag stuffing. They violate YouTube's policies and are the fastest way to lose a channel.

---

# Appendix

## A. Naming conventions

| Item | Pattern | Example |
|---|---|---|
| Episode id | `EP` + 2 or more digits | `EP02` |
| Project folder | `projects/EPxx-slug/` | `projects/EP01-my-topic/` (EP01 is an example ID) |
| Chosen clip | `raw/EPxx/EPxx_Sxx.mp4` | `raw/EP02/EP02_S03.mp4` |
| Alternate clip | `EPxx_Sxx_alt2.mp4` | `EP02_S01_alt2.mp4` |
| Narration | `assets/voice/b01.wav ...` | one per beat |
| Subtitles | `transcripts/EPxx_<name>.srt` | `transcripts/EP02_voiceover.srt` |
| Master render | `projects/.../renders/EPxx_master.mp4` (`_v2` for a new version) | |
| Final exports | `exports/EPxx/EPxx_final_{vertical_9x16,youtube_16x9,feed_4x5}.mp4`; versions `EPxx_final_v2_...` | |
| Thumbnails | `exports/EPxx/thumbnails/EPxx_thumb_{16x9,9x16}.jpg` | |
| Per-episode notes | `references/EPxx/EPxx_{brief,script,research,metadata,qc}.md`, `references/EPxx/EPxx_analytics/` | |

## B. Command reference (after `. .\enable-local-tools.ps1`)

```powershell
.\scripts\setup-video-production.ps1 [-DryRun] [-InstallPython] [-InstallGit] [-InstallClaudeCode] [-InitGit] [-PrefetchModels] [-ProjectRoot <path>]
.\scripts\verify-environment.ps1 [-Json]
.\scripts\new-episode.ps1 -Episode EP02 -Title "..." [-Slug ...]
speak "text" --voice af_heart -o out.wav          # local AI voice
whisper file.wav --model small --language en --fp16 False --output_dir transcripts --output_format all
sfx search <words> [--music];  sfx get <n> [--music]
export-formats master.mp4 --out-dir exports\EPxx --name EPxx_final
cut-shorts long.mp4 --clips "01:10-01:55@left" --srt full.srt
watch "<url or file>" --question "..."
npx hyperframes check --json | snapshot --at 1,5,9 | preview --background | render --quality looks --workers 1 -o renders\EPxx_master.mp4
.\.venv\Scripts\python.exe tools\collect_viral_data.py --queries "<phrase>" --out references\EPxx\EPxx_viral_data.json
```

## C. Assumptions and limits
- **Google Flow, YouTube, TikTok, Instagram and Facebook are manual.** Nothing here logs in to them or publishes.
- **Claude Code runs in the desktop app** on this machine; the `claude` CLI is not installed.
- **Low memory:** this PC had 1.3 to 2.9 GB free of 15.7 GB; renders use `--workers 1`.
- **Whisper runs on the CPU** (slow on long audio). The Kokoro voice has no emotion control.
- **Account-level skills** available in a Claude session are not part of this workspace and are not installed by the setup script.
- **Not verified here:** Flow's commercial-use terms; TikTok and Instagram label menus (they change; confirm in each app); the current maximum Shorts length; a real installation on a second machine (the setup script was verified by syntax checks in PowerShell 5.1 and 7, a dry run, a dry run against an empty folder, and a real repeat run on this machine).
- **Policies and prices change.** Re-read the linked official pages before relying on them.

## D. Changes made to existing files (backups in `logs/backups/`)
- `requirements.txt`: added `kokoro-onnx` and `soundfile` (they were installed but not listed).
- `enable-local-tools.ps1`: fixed the `speak` helper (it was dropping its arguments).
- `CLAUDE.md`: added a pointer to this documentation.
All other items in this framework are new files.

## E. Detailed tool options (moved from CLAUDE.md to keep it short)

**Google Flow clips and publishing.** Clips are generated in Google Flow and posted to YouTube, TikTok, Instagram and Facebook.
- **Prompts and consistency:** `references/flow-prompts/` (`image-video-rules.md`, `style-bible.md`, `prompt-template.md`, `clip-log.csv`). Log every generated clip. Flow downloads go to `raw/EPxx/` and are never edited in place.
- **Character reference images:** create them once in Google Flow (front, three-quarter, face), name them `@name_front`, `@name_three-quarter`, `@name_face`, and write the names in `CLAUDE.md` and `style-bible.md`. In prompts, a recurring character is defined only by these @ images in the SUBJECT line ("[Character] exactly as shown in @name_front, ...") with no repeated text description; the full sentence lives in `style-bible.md` as the master and fallback. If Flow uses other names, find and replace them in the episode's prompts file and `clip-log.csv`. A finished sample is in `examples/`.
- **Ratio and model:** generate clips natively at the ratio you publish (9:16 for Shorts/TikTok/Reels); do not plan to crop 9:16 from 16:9. Platforms accept any AI model's file, so choose the Flow model by quality, length options and credit cost (Veo 3.1 for 8-second shots; Omni Flash 1.2 for Agent editing and Extend) and record it in `clip-log.csv`. In Flow the aspect ratio control is called Orientation, in the generation settings at the bottom of the prompt box.
- **Music:** in-app music (TikTok/Instagram) can only be added inside those apps; for exports use CC0 audio from `sfx`.

**`export-formats`** `<master.mp4> [--srt subs.srt] [--targets youtube,vertical,feed] [--fit blur|crop] [--caption-style bold|yellow] [--out-dir <dir>] [--name <name>] [--crf 20]` creates `exports/<name>/` with 16:9 (YouTube), 9:16 (Shorts/TikTok/Reels) and 4:5 (Facebook/Instagram feed) versions, audio normalised to -14 LUFS, captions placed above app UI on vertical formats.

**`cut-shorts`** `<long.mp4> --clips "01:10-01:55,03:20-04:05@left" --srt transcripts/<name>.srt` (or `--clips-file clips.txt`, one `START-END [@focus] [label]` per line) cuts each moment, crops to 9:16 around the chosen focus (`@left`, `@center`, `@right` or 0.0 to 1.0; `--fit blur` keeps the whole frame), burns in captions re-timed from the full SRT, matches loudness, and saves `exports/<name>/shorts/` plus `shorts.csv`. The crop is a fixed window and does not follow the subject, so frame key action in the centre third when generating 16:9 clips. `/yt-shorts` picks the moments from a transcript first.

**Episode build pattern.** Clips `raw/EPxx/EPxx_Sxx.mp4` -> HyperFrames project `projects/EPxx-slug/` (clips, music, whoosh, animated captions inside the TikTok/Reels/Shorts safe area, AI-generated badge, end card) -> master `projects/EPxx-slug/renders/EPxx_master.mp4` -> `export-formats` -> `exports/EPxx/EPxx_final_*.mp4`. For an AI voiceover use the local Kokoro voice chosen in `brand-kit/voice.md`: `speak "text" --voice <voice> -o out.wav` (wraps `npx hyperframes tts`; the model, about 340 MB, lives in `.tools/cache/hyperframes/tts`; `HYPERFRAMES_PYTHON` is set by the enable script). Keep per-shot narration in `projects/EPxx-slug/assets/voice/`, get word timings with Whisper and time captions to the voice (an optional per-episode build script can generate the files). Captions come from `references/EPxx/EPxx_script.md`. Render with `--workers 1` (low memory). Label the voice as AI-generated when posting.

**`watch` skill** (`skills/watch/`, from github.com/bradautomates/claude-video v0.3.2, MIT): `watch "<url-or-file>" --question "..."` (`--detail transcript` = captions only, `--max-frames N`). Read the report, then view the frame paths it lists. Config is in `.tools\home\.config\watch\.env` (engine local, no speech fallback). YouTube captions are used when present; for local files or caption-less videos there is no transcript, so run `whisper` on the file separately. Options: `skills/watch/SKILL.md`.

**`motion-design` skill** (`skills/motion-design/`, from github.com/LottieFiles/motion-design-skill v1.0.0, MIT, reviewed and unmodified): timing, easing, choreography and emotion-to-motion guidance for animated captions, titles, end cards and transitions in HyperFrames. It is written for UI animation, so adapt its ranges to video; if it disagrees with the HyperFrames skills, HyperFrames' rules win for rendering.

**`yt-*` skills** (eleven: script, package, edit, comment, plan, viral, retention, shorts, seo, chapters, audit; from github.com/jakeschincariol/youtube-agent-skill, MIT) live in `skills/yt-*`; `.claude/skills/yt-*` are junctions so Claude Code loads them from this workspace only. They write only; you upload. Their Python tools run with the workspace venv, for example `.\.venv\Scripts\python.exe .claude\skills\yt-script\hookscore.py --hook "..."`. They read the voice profile from `brand-kit/voice.md`. Source and the one local change: `skills/yt-agent-skill.SOURCE.txt`.