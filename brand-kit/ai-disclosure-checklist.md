# AI disclosure and pre-publish checklist

Your clips come from Google Flow (AI-generated video). Platforms expect that to be labelled, and some detect it automatically. Labelling protects the channel. Menus change often, so confirm the wording on each platform's current upload screen.

## Before you export
- [ ] Flow plan terms checked: commercial use allowed? Does the download carry a visible watermark? Do not remove or hide a watermark if the terms say to keep it; use a plan that gives clean exports instead.
- [ ] Clips checked for glitches (warped hands/faces, garbled text, flicker, audio mismatch). Regenerate rather than hide.
- [ ] No real person's face/voice, no brand logos, no copyrighted characters in the prompts or results.
- [ ] Audio is CC0 (use `sfx`) or comes from the platform's own library when posting in-app. Sources logged in `assets/attributions.md`.
- [ ] Captions proofread (Whisper makes mistakes with names and jargon).

- [ ] If the narration is an AI voice (for example the local Kokoro voice), say so in the description and keep the platform's AI label on.

### What we found in sample Flow clips (checked 2026-11-16; re-check your own clips and plan)
- **Visible watermark:** none seen in the corners of the sampled clips (not every frame was checked).
- **Content Credentials (C2PA):** every sampled Flow clip carries an embedded manifest that labels it AI-generated (`trainedAlgorithmicMedia`), names Google as the generator and mentions SynthID. Editing and re-exporting dropped this manifest from the exported files; that was a side effect of re-encoding, not something done on purpose.
- **SynthID:** an invisible watermark inside the picture and sound itself. It cannot be seen or detected with local tools and is built to survive re-encoding and cropping, so assume it is still present. We do not try to remove or defeat it; the right response is the AI label above.

## Export
- [ ] `export-formats` run on the final master (16:9, 9:16, 4:5 with loudness matched to -14 LUFS).
- [ ] Watched the vertical version once with captions to check nothing is hidden behind app buttons.

## At upload (label AI content)
| Platform | What to do |
|---|---|
| YouTube / Shorts | In the upload details, answer the **altered or synthetic content** question truthfully: set **Altered or synthetic content = Yes** for every video with realistic AI footage (people, places or events a viewer could mistake for real) or an AI voice presented as narration. See `brand-kit/content-policy.md` §1 and `brand-kit/compliance-audit-checklist.md` §3. |
| TikTok | Turn on the **AI-generated content** label in the post settings. |
| Instagram / Facebook | Use the **AI info / AI label** option when posting; Meta may also add a label automatically. |

Google marks Veo output with an invisible SynthID watermark and platforms read content-credential metadata, so do not assume unlabelled AI video goes unnoticed.

## Channel health (YouTube monetisation)
- [ ] Each video adds something of your own: story, voice, commentary, editing, teaching. Channels of near-identical, mass-produced AI clips risk being treated as inauthentic content and losing monetisation.
- [ ] Titles and thumbnails match what the video actually shows.
- [ ] Description includes a short AI-use note if the video could be mistaken for real footage.

## After publishing
- [ ] Add the video to the episode log, keep the master and `raw/` clips backed up.
- [ ] Note retention data for `/yt-retention` once you have enough views.

## File metadata vs. disclosure
- Final exports have tool and encoder metadata stripped (renderer, encoder and x264 tags). That's file hygiene and privacy, not hiding anything.
- It never replaces the disclosure: always set **Altered or synthetic content: Yes** in YouTube Studio when the video has realistic AI scenes or an AI voice.
- Never try to remove or degrade SynthID or any other in-picture AI watermark.
