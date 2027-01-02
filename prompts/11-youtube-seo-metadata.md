# 11 · YouTube title, description and metadata

**Purpose:** write honest, searchable packaging: titles, description, hashtags, chapters (long videos), pinned comment and the AI-disclosure answer.
**Stage:** 11 of 12 (metadata).
**Skills and tools:** `/yt-package`, `/yt-seo`, `/yt-chapters` (only for long videos with a transcript), `brand-kit\voice.md`, `brand-kit\ai-disclosure-checklist.md`.

## Inputs
- The final script and, for long videos, the transcript `.srt`.
- The chosen title/thumbnail pair (prompt 10) and the audience from `voice.md`.

## Outputs
- `references/{EPISODE}/{EPISODE}_metadata.md`: title options (ranked), description, hashtags, tags, chapters, pinned comment, thumbnail recommendation, disclosure answers.
- `references/episode-log.csv` updated (title, hashtags, status).

## Prompt
```text
Write the YouTube metadata for {EPISODE}. Use the yt-package and yt-seo skills (and yt-chapters if the video is over 3 minutes) and read brand-kit/voice.md.

Verify first: references/{EPISODE}/{EPISODE}_script.md and the thumbnails exist. If references/{EPISODE}/{EPISODE}_metadata.md exists, ask before replacing it.

Produce:
1. Five titles with lint results (.claude\skills\yt-package\title.py). Rules: honest (the video delivers it), 60 characters or fewer, a concrete number or name, no keyword stuffing, no "you won't believe". Mark the winner.
2. Description: the first two lines say what the video gives the viewer in the words a person would search; then a short story summary; then "This is a fictional story. Visuals and narration are AI-generated." (fits the voice file). No invented claims.
3. Three search queries this video should win, and confirm the title and first description lines contain their words.
4. Hashtags (3 to 5) and at most 15 tags used for spelling variants only (tags are a weak signal).
5. Chapters only for long-form (first at 00:00, at least three, each at least 10 seconds): python .claude\skills\yt-chapters\chapters.py <transcript.srt> --target 8, then retitle each chapter in 3 to 5 words.
6. A pinned comment that asks one real question or states the next episode, not a request to subscribe.
7. Disclosure: answer YouTube's "altered or synthetic content" question with the reasoning (realistic scenes that did not happen require disclosure; clearly fantastical or animated content may not; when unsure, disclose). Also list the label setting for TikTok and Instagram/Facebook.
Save to references/{EPISODE}/{EPISODE}_metadata.md and update references/episode-log.csv. Nothing is published.
```

## Optimisation rules
- Packaging must not mislead: the thumbnail, title and first 5 seconds must agree.
- Shorts are found mainly by the feed, so title and hook matter more than tags; long-form evergreen videos benefit from search wording.
- Credits: CC0 music and sound effects, and Pixabay footage, need no credit by licence. Long-form: keep Sources and Credits in the description anyway (trust, originality evidence). Shorts: description is the hook line plus "full story in the linked video", one source link, 3 hashtags; no credits. AI disclosure is the Studio "Altered content" setting on every upload, not a description line.
- Shorts titles: 45 characters or fewer, different words from the long video title; set Related video to the long episode.
- Avoid keyword stuffing, repeated tags and unrelated hashtags (against YouTube's terms).

Copy the "Where to do what" table from `documentation/upload-checklist.md` into every upload package, and write its "End screen and cards" section with exact times for this episode (read them from the finished video).

Studio settings at upload (Details, video elements, schedule, after publishing): `documentation/upload-checklist.md`.

## Check before moving on
- [ ] Title length 60 or fewer; description's first two lines carry the search words.
- [ ] AI disclosure answered and recorded.
