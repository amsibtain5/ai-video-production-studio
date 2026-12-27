# Quick start

The short version of `video-production-guide.md`. Open **Claude Code in this folder** (the Claude desktop app, Code tab, project = the folder you installed this workspace in, e.g. `D:\AI-Video`); it reads `CLAUDE.md` automatically and runs `. .\enable-local-tools.ps1` for you. If you type commands yourself, start every new terminal with `. .\enable-local-tools.ps1`.

**First time with a new channel or character:** fill in the placeholders listed in `new-channel-setup.md` (voice, style bible, character images) before step 1.

Health check any time: `.\scripts\verify-environment.ps1`

## 1. Start a new video project
```powershell
.\scripts\new-episode.ps1 -Episode EP02 -Title "Working title" -Slug my-topic
```
(`EP02` and `my-topic` are examples; use your own episode number and a short slug.) Creates `raw\EP02`, `projects\EP02-my-topic`, `exports\EP02\thumbnails`, `references\EP02\EP02_brief.md` and a row in `references\episode-log.csv`. Then tell Claude:
```text
Research the idea for EP02 in my niche "[your niche]". Follow prompts/01-video-idea-research.md.
```
Next prompts in order: `prompts/02` script, `03` scene breakdown, `04` Flow prompts.

## 2. Where to put generated clips
Download from Google Flow into `raw/EP02/` and name them `EP02_S01.mp4`, `EP02_S02.mp4` ... (alternates `EP02_S01_alt2.mp4`). Never edit files in `raw/`. Then:
```text
Check every clip in raw/EP02 with ffprobe and a contact sheet; report anything not 1080x1920, a different fps or length, or glitchy. Follow prompts/04, "Validate clips".
```

## 3. Where to put voiceovers, music and SFX
| What | Where |
|---|---|
| Voiceover (one file per beat) | `projects/EP02-my-topic/assets/voice/b01.wav ...` |
| Your own recording | keep the original anywhere safe; Claude works on a copy in `assets/voice/` |
| Music | `assets/music/` (CC0 only: `sfx search "soft hopeful" --music`, then `sfx get 1 --music`) |
| Sound effects | `assets/sfx/` (`sfx search whoosh`, `sfx get 1`) |

Generate the narration:
```text
Generate the narration for EP02 with the local voice. Follow prompts/05-voiceover-generation.md, approach A.
```

## 4. Invoke the skills
Type the skill name or describe the job:
```text
/yt-viral rank references/EP02/EP02_viral_data.json and tell me which idea I could make this week
/yt-script write EP02: 8 beats, 24 words each, US English, five scored hooks
/yt-package ten titles for EP02, lint them, keep two with thumbnail briefs
/yt-seo write the description and hashtags for EP02
/yt-retention analyse references/EP02/EP02_analytics/retention.csv
/watch exports/EP02/EP02_final_vertical_9x16.mp4 and tell me if any frame looks glitchy
```
Skills never publish anything.

## 5. Request video editing
```text
Edit EP02. Follow prompts/07-video-editing.md and use the hyperframes skill: sequence the approved clips in order, add the narration, music and a whoosh, animated captions and an AI badge inside the safe area, run the check, show me the preview, wait for my OK, then render and export all formats.
```
Result: `projects/EP02-my-topic/renders/EP02_master.mp4`, then `exports/EP02/`.

## 6. Generate subtitles
```text
Transcribe projects/EP02-my-topic/assets/audio/voiceover.wav with Whisper into transcripts/ as srt and vtt. Follow prompts/06-whisper-transcription.md and check the timing against the audio length.
```
By hand: `whisper "file.wav" --model small --language en --fp16 False --output_dir transcripts --output_format all`

## 7. Generate a thumbnail
```text
Create thumbnails for EP02. Follow prompts/10-thumbnail-generation.md: lint ten titles, pick the thumbnail text, extract candidate frames, build the 16:9 and 9:16 versions, and test them at small size.
```
Result: `exports/EP02/thumbnails/`.

## 8. Generate YouTube metadata
```text
Write the YouTube metadata for EP02. Follow prompts/11-youtube-seo-metadata.md: titles with lint results, description, hashtags, pinned comment and the AI-disclosure answers. Save to references/EP02/EP02_metadata.md.
```

## 9. Validate the final video
```text
Run the quality check for EP02. Follow prompts/12-video-quality-check.md. Only read and report; change nothing.
```
Quick manual check:
```powershell
. .\enable-local-tools.ps1
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate:format=duration -of default=nw=1 exports\EP02\EP02_final_vertical_9x16.mp4
```
Expect 1080x1920, 24 fps, duration equal to the plan, `aac` audio.

## 10. Where to find the final output
`exports/EP02/`:
- `EP02_final_vertical_9x16.mp4` for Shorts, TikTok and Reels
- `EP02_final_youtube_16x9.mp4`, `EP02_final_feed_4x5.mp4`
- `thumbnails/EP02_thumb_16x9.jpg`, `EP02_thumb_9x16.jpg`

Before you post: label the video as AI-generated on every platform (`brand-kit/ai-disclosure-checklist.md`). Upload is manual. After a few days, export the analytics and use `prompts/13-youtube-analytics-review.md`. Studio settings step by step: `documentation/upload-checklist.md`.

## New machine
```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\setup-video-production.ps1 -InstallPython -InstallGit     # add -DryRun first to preview
.\scripts\verify-environment.ps1
```
Details: `video-production-guide.md`, section 1.4.
