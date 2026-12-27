# Content and Policy Rulebook (template)

Checked 2026-12-13 against YouTube's public help pages (sources at the bottom). Policies change: re-check these pages every 3 months and whenever YouTube announces an update. Claude follows this file at every stage; nothing that breaks it goes into a video. Fill in the `[FILL IN]` parts for your channel.

## 1. AI disclosure (YouTube)
- **At upload:** in YouTube Studio, answer **"Altered or synthetic content" = Yes** whenever a video contains realistic AI footage (people, places or events a viewer could mistake for real) or an AI voice presented as narration. YouTube then adds a label. Disclosing does not limit reach or monetisation; not disclosing realistic AI content risks labels added by YouTube, removal, or penalties for repeat cases.
- **In the description:** add a line such as "Narration and some visuals in this video are created with AI tools; the script is researched and checked by hand."
- **Not needed:** a label inside the video or in the title. Clearly unrealistic graphics (diagrams, motion graphics, cartoons) and AI help with scripting don't need disclosure on their own.
- Never present AI footage as real footage of a named place, company, event or person. Inside a real-event section, label realistic AI shots on screen ("AI illustration").

## 2. Monetisation: inauthentic content (YouTube Partner Program)
YouTube does not monetise mass-produced or repetitive content, including template-made AI videos that add no original insight. Every video must show clear human value:
- an original, researched script with sources (no reused or spun scripts);
- a distinct structure per video (not the same template with nouns swapped);
- your own explanations, diagrams and graphics, not just a slideshow of AI clips;
- no AI persona presenting sensitive topics (health, finance, legal, news) as if a real expert.

## 3. Titles, thumbnails, descriptions (spam and deceptive practices)
- The video must deliver what the title and thumbnail promise. No fake urgency, no "secret they don't want you to know" framing, no thumbnail scene that never appears.
- No keyword stuffing in descriptions or tags; tags and keywords must match the video.
- No misleading claims of danger, disasters or events that didn't happen.

## 4. Footage, images and graphics
| Source | Allowed? | Conditions |
|---|---|---|
| Google Flow clips | Yes | Your Flow plan must allow commercial use; never remove a required watermark; no real people, logos or brands in prompts. |
| US federal government / NASA footage | Yes | Usually public domain; check each item's page (some carry third-party rights); log it. |
| Internet Archive / Prelinger | Yes, if marked public domain | Check each item's rights statement; log it. |
| Wikimedia Commons | Yes, per file | Only CC0, public domain, or CC BY / BY-SA with the credit added to the description. Log the exact licence. |
| Pixabay | Yes | Pixabay Content License allows YouTube use, no attribution needed; no misleading use; logos, trademarks and identifiable people may carry separate rights. Skip clips from accounts that look like re-uploaders. Log it anyway. |
| Pexels | Yes (verified 2026-12-21) | Pexels licence: free use including commercial, no attribution needed, editing allowed. Not allowed: showing identifiable people in a bad light, implying endorsement by people or brands in the clip, reselling unaltered copies. Avoid clips with identifiable faces or logos; save the clip's page URL and log it. |
| Other YouTube videos, TV, news, films, games | **No** | Analysis only (transcripts, pacing, comments). Never reused in your videos. |
| Google Maps / Google Earth screenshots | No (without following Google's attribution rules) | Use public-domain map data (e.g. Natural Earth) for your own maps. |

## 5. Music and sound
- CC0 or public domain only (rule 3 in `CLAUDE.md`), fetched with `sfx` and logged in `assets/attributions.md`.
- No trending or commercial tracks. Even public-domain music can trigger Content ID claims on someone else's recording, so keep the attribution log as proof.
- YouTube Audio Library is safe on YouTube but is not CC0; using it needs a rule change first.

## 6. Fonts
- Use fonts under the **SIL Open Font License** (e.g. Inter, Barlow, Oswald from Google Fonts): free for commercial video and thumbnails. Keep the OFL.txt next to the font files and log them.
- Don't assume a system font (e.g. a Windows font) is licensed for commercial graphics; check first or use an OFL font.
- Channel font: `[FILL IN]`.

## 7. People, brands and places
- No real person's face, voice or likeness; no voice cloning of anyone but yourself.
- No logos or brand names in AI footage. Brands may be named in narration only for factual explanation, never implying endorsement.
- Real places only in licensed footage, your own maps or diagrams.

## 8. Facts and safety
- Every number and claim has a source, listed in the episode research file and the pinned comment.
- No step-by-step detail that helps someone cause harm (attacks, bypassing safety systems, dangerous experiments).

## 9. Logging
Every external file (footage, image, music, sound, font) gets one line in `assets/attributions.md`: file name, title, author, licence, source URL, date.

## Sources (checked 2026-12-13)
- Disclosing use of altered or synthetic content: https://support.google.com/youtube/answer/14328491
- YouTube monetisation policies (inauthentic content): https://support.google.com/youtube/answer/1311392
- Spam, deceptive practices and scams policies: https://support.google.com/youtube/answer/2801973
- Pixabay content licence: https://pixabay.com/service/license/ and FAQ https://pixabay.com/service/faq/
- Pexels licence (read 2026-12-21): https://www.pexels.com/license/
