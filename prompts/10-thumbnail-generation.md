# 10 · Thumbnail generation

**Purpose:** create thumbnails (16:9 for YouTube, 9:16 cover for Shorts/TikTok/Reels) that stay readable at feed size and match the title.
**Stage:** 10 of 12 (thumbnail).
**Skills and tools:** `/yt-package` (`title.py`: title and thumbnail text as a pair), FFmpeg (frame extraction), the Chrome used by HyperFrames (renders an HTML layout to PNG). There is **no image-generation tool** in this workspace: thumbnails are built from your video frames or from images you create elsewhere (Flow image tool).

## Inputs
- The video clips or final video, plus the title candidates.
- Brand elements in `brand-kit/` (thumbnail style in `brand-kit/voice.md`). An "AI" tag on the thumbnail is optional; disclosure is done at upload ("Altered or synthetic content").

## Outputs
- 3 to 4 options in `exports/{EPISODE}/thumbnails/` named `{EPISODE}_thumb_<ID>_<slug>.png` (1280x720, under 2 MB, checked at feed size), plus `{EPISODE}_thumb_9x16.jpg` (1080x1920) for Shorts if needed. Pick a main one and a Test & compare set of 3, recorded in `exports/{EPISODE}/{EPISODE}_upload_package.md`.
- Title and thumbnail text recorded in `references/episode-log.csv`.

**Thumbnail standard (applies to every video): the thumbnail is the backbone of the video.** Give it as much care as the script, and do not upload until it is right.
1. **Study first.** Collect 20 to 25 thumbnails of videos that beat their own channel's median by 3x or more (`/yt-viral`), after asking before the download. Keep them in `inspirations/` (never committed), for reference only: never reuse their images, words or layouts one to one.
   **Idea before polish:** start from a contradiction the viewer can see (the picture and the words, or two things in the picture, cannot both be true). In a study of 1,250 hits against ordinary videos of the same channels, hits were not brighter or more colourful, only slightly simpler.
2. **One giant, realistic hero** filling 50-70% of the frame, in a state that looks impossible, hidden or about to fail (joined to something it should not be, cut open, torn open, upside down).
   **One picture, one light:** make the hero scene as a single photorealistic image (write the prompt to `references/flow-prompts/image-video-rules.md`, with no text, no logos, no people, and one empty side for the words; the owner generates it, 2 to 4 versions; Claude adds the words and colour). Cut-outs joined from different clips look fake; use them only as rough drafts.
   **Every object the idea needs must be big:** if the idea depends on two things (for example a switch and a machine), each fills at least a quarter of the frame. Say this in the image prompt.
3. **Reveal the hidden part:** a cutaway, a glowing inside, or a torn-paper edge that shows the cause next to the effect.
4. **0 to 4 words,** never repeating the title. At most one short label, with one curved arrow if something needs pointing at.
5. **Cinematic light and two opposite colours** (for example warm sunset against blue water), real depth and shadows. Bright and simple: a calm background, no piles of badges or stickers.
6. **Three clearly different ideas per video,** used together in Test & compare. Keep the bottom-right corner clear for the duration badge, and keep words at least 40 px from every edge.
7. **Feed test before showing it:** place it at about 280 px and 160 px among viral thumbnails. It must be understood in one second and look as strong as its neighbours.
8. **True to the video:** the viewer gets the answer the picture promises. A symbolic picture is fine when the video delivers its idea, best within the first 30 seconds; when possible, show the thumbnail picture or something very close to it early in the video.

## Prompt
```text
Create thumbnails for {EPISODE}. Follow CLAUDE.md. Use the yt-package skill.

Verify first: the final video or the clips exist; exports/{EPISODE}/thumbnails/ does not already contain {EPISODE}_thumb_* (if it does, ask before replacing; otherwise write _v2).

1. Write 10 title candidates, lint them (.\.venv\Scripts\python.exe .claude\skills\yt-package\title.py <titles.txt>), then test 4 thumbnail texts against the best title (--title "..." --thumb "..."). Rules: thumbnail text 3 words or fewer, different words from the title, a number or name in the title.
2. Study 20 to 25 proven viral thumbnails (see the standard above) and note what they share. Then choose frames: extract candidates with ffmpeg (-ss <t> -frames:v 1), highest resolution first, one clear object each. Show me a comparison sheet.
3. Design three different ideas to the thumbnail standard (HTML rendered with the HyperFrames Chrome, headless screenshot): cut the hero object out with an SVG clip path, combine real pictures, reveal the hidden part, large readable text (at least 20% of the height), one accent colour. For the 9:16 cover keep text inside x 120 to 780 and y 288 to 1248.
4. Evaluate: shrink each thumbnail to 320 px wide and describe what is still readable. If the text is not readable at that size, enlarge it or cut words.
5. Save JPG files (quality 90 or better, under 2 MB for YouTube) and update references/episode-log.csv (thumbnail_text, thumbnail_files).
Do not use a real person's face, a logo you do not own, or text promising something the video does not deliver.
```

## Checklist
| Check | Standard |
|---|---|
| Size and format | 1280x720 JPG/PNG under 2 MB (YouTube); 9:16 cover 1080x1920 |
| Readable at feed size | text legible at about 320 px wide |
| Contrast | text against a dark or blurred area, outline 8 to 12 px |
| Faces/expressions | one clear face or subject; a fictional character is fine |
| One focal point | a single subject, no clutter; the eye lands on the face or object, then the text |
| Colour and type | at most 3 colours and 1 font family; strong contrast between subject and background |
| YouTube overlays | keep the bottom-right corner clear (the duration badge covers it) |
| Consistency | same fonts and accent color across episodes |
| Honesty | the thumbnail shows something that is in the video |

## Check before moving on
- [ ] Title and thumbnail text are a pair (the linter shows no "duplicate").
- [ ] Both thumbnails are saved and logged.
