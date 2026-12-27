# AI Video Production Studio

A Windows workspace for making short AI videos with Claude Code. Everything installs **inside this folder** (nothing global). You generate clips in Google Flow, and Claude helps with research, scripts, voiceover, captions, editing, thumbnails, exports and publishing notes.

> New here? Follow **"Start here"** below, in order. Do not skip step 3 (verify).

## What you need first
| Need | Notes |
|---|---|
| Windows 10 or 11 with PowerShell | The setup script is Windows-only |
| About 8 GB free disk space | Tools and models download into this folder (about 6 GB) |
| Internet connection | For the first setup and model downloads |
| The Claude desktop app (Code tab), signed in | A paid Claude plan is required for Claude Code. Sign-in is always manual. |
| Python 3.10 to 3.13 and Git | Optional to install yourself: the setup script can install them with `-InstallPython -InstallGit` |
| A Google Flow account | Only for generating AI clips; you can skip it to try everything else |

## Start here (setup, about 20 minutes)
1. **Get the files.** `git clone <your-repo-url>` and open the folder (any folder name works).
2. **Open PowerShell in that folder** and preview the setup without changing anything:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\scripts\setup-video-production.ps1 -DryRun
   ```
3. **Run the real setup**, then verify:
   ```powershell
   .\scripts\setup-video-production.ps1 -InstallPython -InstallGit
   .\scripts\verify-environment.ps1
   ```
   Expect every required check to pass. The report in `logs/` lists anything you must do by hand.
4. **Open the folder in the Claude desktop app** (Code tab, "Select folder"). Claude reads `CLAUDE.md` and activates the local tools by itself.
5. **Fill in your channel** (voice, look, characters): see `documentation/new-channel-setup.md`.
6. **Make your first video:** see `documentation/quick-start.md`.

If anything fails, see "Troubleshooting" in `documentation/video-production-guide.md` (section 1.7). Re-running the setup is always safe: it skips what is already installed and never overwrites your files.

## What to read, in order
| # | File | Read it to learn |
|---|---|---|
| 1 | `README.md` (this file) | What this is, how to set it up |
| 2 | `documentation/quick-start.md` | Copy-paste actions: new episode, where files go, editing, subtitles, thumbnail, metadata, final check |
| 3 | `documentation/new-channel-setup.md` | What to fill in for a new channel or character |
| 4 | `documentation/video-production-guide.md` | The full reference: architecture, every folder, every skill (section 1.5), the 12-stage workflow, reach and policy advice, troubleshooting |
| 5 | `prompts/01` to `13` | One ready prompt per production stage |
| 6 | `brand-kit/ai-disclosure-checklist.md` | What to do before you publish (AI labels, platform rules) |
| 7 | `CLAUDE.md` | The rules Claude follows in this workspace (your preferences live here) |

## End-to-end workflow (12 stages)
Green boxes are done by Claude with the skill or tool named in them; orange boxes are manual steps by you. Each stage has a ready prompt in `prompts/` (file numbers in brackets).

```mermaid
flowchart TD
  subgraph PLAN["PLAN"]
    S1["1 Idea and research [01]<br/>/yt-viral · collect_viral_data.py"]
    S2["2 Script [02]<br/>/yt-script"]
    S3["3 Scene breakdown [03]<br/>shot table in references/"]
    S1 --> S2 --> S3
  end
  subgraph MAKE["MAKE"]
    S4["4 AI clips [04]<br/>Flow prompts from style-bible.md"]
    S4M["Generate in Google Flow<br/>save to raw/EPxx/"]
    S5["5 Voiceover [05]<br/>speak (Kokoro)"]
    S6["6 Transcription [06]<br/>whisper: word timings, SRT"]
    S7["7 Music and SFX [09]<br/>sfx (CC0 only)"]
    S4 --> S4M --> S5 --> S6 --> S7
  end
  subgraph EDIT["EDIT"]
    S8["8 Edit and compose [07, 08]<br/>hyperframes + /motion-design<br/>captions, overlays, end card"]
    S9["9 Quality check [12]<br/>ffprobe · /watch"]
    S8 --> S9
  end
  subgraph PUBLISH["PACKAGE AND PUBLISH"]
    S10["10 Thumbnail [10]<br/>/yt-package + hyperframes still"]
    S11["11 Title and metadata [11]<br/>/yt-package · /yt-seo · /yt-chapters"]
    S12["12 Export [07]<br/>export-formats: 16:9, 9:16, 4:5"]
    S13["Label as AI, upload by hand<br/>ai-disclosure-checklist.md"]
    S10 --> S11 --> S12 --> S13
  end
  subgraph LEARN["LEARN"]
    S14["Analytics review [13]<br/>/yt-retention · /yt-audit"]
    S15["Next uploads<br/>/yt-plan · /yt-comment"]
    S14 --> S15
  end
  S3 --> S4
  S7 --> S8
  S9 --> S10
  S13 --> S14
  S15 -.->|"next episode"| S1
  LONG["Long video?<br/>/yt-shorts + cut-shorts"]
  S9 -.-> LONG -.-> S12
  classDef auto fill:#e6f4ea,stroke:#2e7d32,color:#1b1b1b
  classDef manual fill:#fff3e0,stroke:#ef6c00,color:#1b1b1b
  class S1,S2,S3,S4,S5,S6,S7,S8,S9,S10,S11,S12,S14,S15,LONG auto
  class S4M,S13 manual
```

Which skill or tool at which stage:

| Stage | Skill or tool | Prompt | Result is saved in |
|---|---|---|---|
| 1 Idea and research | `/yt-viral`, `tools/collect_viral_data.py` | `prompts/01` | `references/EPxx/EPxx_research.md` |
| 2 Script | `/yt-script` (reads `brand-kit/voice.md`) | `prompts/02` | `references/EPxx/EPxx_script.md` |
| 3 Scene breakdown | Claude and the style bible | `prompts/03` | `references/EPxx/EPxx_brief.md` |
| 4 AI clips | Google Flow (manual), `references/flow-prompts/` | `prompts/04` | `raw/EPxx/`, `clip-log.csv` |
| 5 Voiceover | `speak` | `prompts/05` | `projects/EPxx-slug/assets/voice/` |
| 6 Transcription | `whisper` | `prompts/06` | `transcripts/` |
| 7 Music and SFX | `sfx` | `prompts/09` | `assets/music/`, `assets/sfx/` |
| 8 Edit and compose | `hyperframes` skills, `/motion-design` | `prompts/07`, `08` | `projects/EPxx-slug/renders/` |
| 9 Quality check | `ffprobe`, `/watch` | `prompts/12` | `references/EPxx/EPxx_qc.md` |
| 10 Thumbnail | `/yt-package`, `hyperframes` | `prompts/10` | `exports/EPxx/thumbnails/` |
| 11 Title and metadata | `/yt-package`, `/yt-seo`, `/yt-chapters` | `prompts/11` | `references/EPxx/EPxx_metadata.md` |
| 12 Export and publish | `export-formats`, the AI checklist (upload is manual) | `prompts/07` | `exports/EPxx/` |
| Review | `/yt-retention`, `/yt-audit`, `/yt-plan`, `/yt-comment` | `prompts/13` | `references/EPxx/EPxx_analytics/` |

## What goes where
| Folder | Put here | Who fills it |
|---|---|---|
| `raw/EPxx/` | Original clips from Flow, named `EPxx_S01.mp4`, `EPxx_S02.mp4` ... Never edit them. | You |
| `references/` | Scripts, research, `EPxx_brief.md`, logs. `flow-prompts/` holds the style bible, prompt template and `clip-log.csv`. | Claude and you |
| `brand-kit/` | `voice.md` (how the channel sounds), logos, intro/outro, colours, the AI-disclosure checklist | You |
| `assets/` | `music/`, `sfx/` (CC0 only, fetched with `sfx`), `images/` (character references), `fonts/` | You and `sfx` |
| `projects/EPxx-slug/` | The working project for one episode (HyperFrames files, voice files, renders) | Claude |
| `exports/EPxx/` | Finished videos (16:9, 9:16, 4:5) and `thumbnails/` | Claude |
| `transcripts/` | Whisper subtitles (`.srt`, `.txt`) | Whisper |
| `b-rolls/`, `inspirations/` | Cutaway footage; videos and styles you like, with notes | You |
| `skills/` | The local Claude skills (each has a `SKILL.md`) | Do not edit casually |
| `prompts/`, `templates/`, `scripts/`, `tools/`, `documentation/` | The framework itself | Part of the repository |
| `examples/` | A filled-in sample channel to copy the structure from | Reference |
| `.tools/`, `.venv/`, `node_modules/`, `logs/` | Installed tools and logs, created by setup, never committed | Setup |

Every folder has its own `README.md`.

## How to start video editing
1. `.\scripts\new-episode.ps1 -Episode EP01 -Title "Working title" -Slug my-topic`
2. Generate clips in Flow, save them in `raw/EP01/` as `EP01_S01.mp4` ...
3. In Claude, paste the editing prompt from `documentation/quick-start.md` (section 5). Claude builds the project in `projects/`, adds voice, music, captions and a whoosh, shows a preview, and waits for your OK before rendering.
4. Final files appear in `exports/EP01/`. Run the check in section 9 of the quick start, then follow the AI-disclosure checklist and upload by hand.

## How to use each skill and tool
Ask Claude in plain words, or type the skill name. Skills only write text; **none of them publish anything**. Full detail for each (inputs, outputs, examples) is in `documentation/video-production-guide.md`, section 1.5, and in each skill's own `skills/<name>/SKILL.md`.

| Skill (type this) | Use it to | Example prompt |
|---|---|---|
| `/yt-viral` | Find what works in your niche | `/yt-viral rank references/EPxx/EPxx_viral_data.json and tell me which idea to make` |
| `/yt-script` | Write hooks and a script | `/yt-script write EP01: 8 beats, 24 words each` |
| `/yt-package` | Titles and thumbnail text, linted as a pair | `/yt-package ten titles for EP01, keep two` |
| `/yt-seo` | Description, tags, hashtags | `/yt-seo write the description and hashtags for EP01` |
| `/yt-chapters` | Chapters that YouTube accepts | `/yt-chapters from transcripts/EP01.srt` |
| `/yt-edit` | Cut list from a transcript (dead air, retakes) | `/yt-edit tighten transcripts/talk.srt` |
| `/yt-shorts` | Pick Shorts moments from a long video | `/yt-shorts which moments of this transcript work as Shorts?` |
| `/yt-retention` | Read a retention export and fix pacing | `/yt-retention analyse references/EP01/EP01_analytics/retention.csv` |
| `/yt-comment` | Draft comment replies in your voice | `/yt-comment reply to these comments` |
| `/yt-plan` | Plan a week or month of uploads | `/yt-plan plan next month, 3 videos a week` |
| `/yt-audit` | Audit a channel | `/yt-audit <channel URL>` |
| `/watch` | Let Claude watch a video or YouTube URL | `/watch exports/EP01/EP01_final_vertical_9x16.mp4 and tell me if any frame looks glitchy` |
| `/motion-design` | Motion principles for captions, titles, transitions | `Animate the captions with /motion-design principles` |
| `hyperframes` skills | Build videos from HTML (editing, captions, overlays, render) | `Edit EP01 with the hyperframes skill` |

The `hyperframes` skills are installed per user, not in this repository. After the setup, run `npx hyperframes skills update` once (inside an activated terminal).

Command-line tools (Claude runs them for you, or type them after `. .\enable-local-tools.ps1`):

| Tool | What it does | Example |
|---|---|---|
| `whisper` | Speech to text and subtitles | `whisper "file.wav" --model small --language en --fp16 False --output_format all --output_dir transcripts` |
| `speak` | Local AI voiceover (Kokoro) | `speak "Hello." --voice af_heart -o out.wav` |
| `earshot` | Make a sound effect from words, offline and free to use | `earshot make "a deep whoosh" -o assets\sfx\whoosh_01.wav` |
| `sfx` | Search and download CC0 sound effects and music | `sfx search whoosh` then `sfx get 1` |
| `yt-dlp` | Download public videos for research | `yt-dlp "<url>"` |
| `export-formats` | One master video to 16:9, 9:16 and 4:5 | `export-formats master.mp4 --srt subs.srt` |
| `cut-shorts` | Cut vertical Shorts from a long video | `cut-shorts long.mp4 --clips "01:10-01:55"` |
| `openfilm` | Timeline editor in the browser: change a video by hand or point at it and ask Claude | `openfilm open projects\EP01-slug-openfilm` |
| `npx hyperframes` | HTML to video: `check`, `preview`, `render` | `npx hyperframes render --workers 1` |
| FFmpeg | Cut, convert, mix, burn subtitles | used by the tools above |

Run `. .\enable-local-tools.ps1` at the start of every new terminal you type in yourself; it switches the local tools on for that terminal only. Claude does this automatically.

## Rules to remember
- Never edit anything in `raw/`.
- Audio must be CC0 / public domain (the `sfx` tool enforces this).
- Label AI-generated content on every platform before publishing.
- Back up `raw/`, `exports/`, `brand-kit/` and `references/` yourself; they are not in the repository and cannot be rebuilt.

## Licence and credits
- This repository's own files (scripts, prompts, templates, documentation, tools) are released under the MIT licence: see `LICENSE`.
- Third-party skills in `skills/` keep their own licences: `watch` (bradautomates/claude-video, MIT), `motion-design` (LottieFiles/motion-design-skill, MIT) and the `yt-*` skills (jakeschincariol/youtube-agent-skill, MIT). Full credits, authors, licences and the list of tools the setup downloads are in `third-party-notices.md`.
- Your own videos and channel content are yours; check the terms of the AI services you use (for example Google Flow) before publishing commercially.
