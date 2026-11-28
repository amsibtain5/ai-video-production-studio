# New channel setup: what to fill in

This workspace is generic. Nothing in the framework (`scripts/`, `prompts/`, `templates/`, `documentation/`, `CLAUDE.md`) depends on a particular channel, character or folder name. Everything specific to a channel lives in the files below, each marked with `[FILL IN: ...]` placeholders. Fill them in once, in this order. A finished sample (another channel) is in `examples/`; copy its structure, not its content.

Folder name: install the workspace in any folder (for example `D:\AI-Video`). Scripts find their own location; no path is hardcoded.

## 1. Decide the channel (5 minutes, on paper)
| Question | Example answers (yours will differ) |
|---|---|
| Niche and promise | "calm science explainers", "short mystery stories", "cooking in 60 seconds" |
| One viewer | age range, country, platform, sound on or off |
| Format | vertical 9:16 or widescreen 16:9, length, shots per video |
| Narrator | AI voice (choose a Kokoro voice) or your own recording |
| Recurring character(s) | none, one, or several; person, animal, robot, mascot or object |

## 2. Files to fill in
| File | What goes in | Suggested content |
|---|---|---|
| `brand-kit/voice.md` | Audience, narrator personality, spelling and language, the Kokoro voice, banned and favourite words, claims you will not make, format, two example lines | Run `speak --list`, listen to 2 or 3 voices, keep one. If you record yourself, delete the AI-narrator lines. |
| `references/flow-prompts/style-bible.md` | Look (style, colours, lighting, camera), aspect ratio, clip length, characters, things to avoid, audio mood | One sentence per character, written once, in the same words every time. Pick your camera style with `references/flow-prompts/cinematography-guide.md` |
| `CLAUDE.md` section "Google Flow clips" | The `Character reference images` and `Channel profile` lines | Names of your Flow @ reference images, niche, audience, voice |
| `CLAUDE.md` section "How I like my videos edited" | Pacing, caption style, intro/outro, colour grade, export settings | Leave "not set" until you know your taste; Claude then uses the defaults |
| `brand-kit/` | Logo, intro, outro, colours, fonts | Put the files here; mention them in `CLAUDE.md` |
| `references/` | Niche research, `EPxx_script.md` per episode | Use `prompts/01` and `prompts/02` |
| `references/flow-prompts/clip-log.csv` | Created from the template; one row per generated clip | Filled as you generate |
| `references/episode-log.csv` | Created from the template; one row per episode | `new-episode.ps1` adds a row for each episode |

## 3. Characters (only if your channel has them)
1. Write the master sentence in `style-bible.md` (who it is, build, colours, clothing or surface, marks).
2. In Google Flow, generate and keep three reference images: front, three-quarter and face. Name them `@<name>_front`, `@<name>_three-quarter`, `@<name>_face`. Flow accepts up to three references per prompt.
3. Save copies in `assets/images/`.
4. Write the names into `style-bible.md` and the `CLAUDE.md` line.
5. In every prompt (`prompts/04`) the SUBJECT line says "[Character] exactly as shown in @..., @... and @..." and does not repeat the description. Lead with the view that matters for the shot.
6. No characters? Delete the character section's placeholders and describe the subject in each prompt.

Suggestions by channel type: a presenter-less story channel needs one or two characters and a fixed look; an explainer channel needs a consistent graphic style instead of characters (describe it in "Channel look"); a product or tutorial channel needs screen recordings in `raw/` and no Flow characters.

## 4. First episode
```powershell
.\scripts\verify-environment.ps1
.\scripts\new-episode.ps1 -Episode EP01 -Title "Working title" -Slug my-topic
```
Then follow `quick-start.md` and the numbered files in `prompts/`.

## 5. Before publishing
Run through `brand-kit/ai-disclosure-checklist.md`. It is platform policy, not channel-specific, and applies to every channel.

## Resetting to a blank channel
`templates/voice.template.md` and `templates/style-bible.template.md` hold clean copies of the two main profile files. To start another channel in a new copy of the workspace, delete (or rename) `brand-kit/voice.md` and `references/flow-prompts/style-bible.md` and run `.\scripts\setup-video-production.ps1`; it recreates them from the templates and never overwrites a file that exists.
