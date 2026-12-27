# Third-party notices

The root `LICENSE` (MIT) covers the original files in this repository: the scripts, prompts, templates, documentation and tools written for this workspace. It does **not** replace the licences of the third-party work below, which keeps its own terms.

## Included in this repository
Each keeps its original licence file. Do not remove these files or their copyright notices.

| Item | Author | Licence | Source | Where |
|---|---|---|---|---|
| `yt-*` skills (11) | Jake Schincariol | MIT | https://github.com/jakeschincariol/youtube-agent-skill (commit a2feb21) | `skills/yt-*`, licence: `skills/yt-agent-skill.LICENSE`, notes: `skills/yt-agent-skill.SOURCE.txt` |
| `watch` skill | Bradley Bonanno | MIT | https://github.com/bradautomates/claude-video (v0.3.2) | `skills/watch/`, licence: `skills/watch/LICENSE`, notes: `skills/watch/SOURCE.txt` |
| `motion-design` skill | LottieFiles | MIT | https://github.com/LottieFiles/motion-design-skill (v1.0.0) | `skills/motion-design/`, licence: `skills/motion-design/LICENSE`, notes: `skills/motion-design/SOURCE.txt` |

The only local change to a third-party skill: in the `yt-*` skills the voice-profile path was changed to `brand-kit/voice.md`.

## Downloaded by the setup script (not included in the repository)
`scripts/setup-video-production.ps1` installs these on each user's own machine. Their licences apply to that use; check each project for current terms.

| Tool | Used for | Project |
|---|---|---|
| Node.js | Runs HyperFrames | https://nodejs.org |
| FFmpeg | Cutting, mixing, encoding | https://ffmpeg.org (the build's licence depends on the build; see https://ffmpeg.org/legal.html) |
| HyperFrames | HTML to video | https://www.npmjs.com/package/hyperframes |
| OpenFilm | Timeline video editor (MIT) | https://github.com/openfilm/openfilm |
| OpenAI Whisper | Transcription | https://github.com/openai/whisper |
| yt-dlp | Downloads for research | https://github.com/yt-dlp/yt-dlp |
| Kokoro and kokoro-onnx | Local AI voice | https://github.com/thewh1teagle/kokoro-onnx |
| Earshot | Makes sound effects from words, offline (MIT; its sounds are free to use, learned from CC0 recordings) | https://github.com/Leonxlnx/earshot |
| PyTorch | Runs Whisper | https://pytorch.org |

## Audio
The workspace only fetches CC0 / public-domain audio with the `sfx` tool, or makes sound effects locally with `earshot`. Sources of any audio you download are logged in `assets/attributions.md`. CC0 does not require credit, but the log records where each file came from.

## Your own content
The videos, voices, characters, scripts and thumbnails you make with this workspace are yours. Check the terms of the AI services you use (for example Google Flow) for commercial use and attribution before publishing.
