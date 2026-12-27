# 13 · Analytics review and next-video plan

**Purpose:** turn real viewer data into specific changes for the next episode.
**Stage:** post-publication (Part 4 of the guide).
**Skills and tools:** `/yt-retention` (`retention.py`), `/yt-audit` (channel level, needs about 10 videos), `/yt-script` (`hookscore.py`), `/yt-package`, `/yt-plan`, `/yt-comment`.

## Inputs (you export them; Claude cannot log in to YouTube)
- Retention CSV: YouTube Studio > the video > Analytics > Engagement > audience retention chart > download. Save as `references/{EPISODE}/{EPISODE}_analytics/retention.csv`.
- For Shorts: the "Viewed vs swiped away" percentages and average view duration (write them in `references/{EPISODE}/{EPISODE}_analytics/shorts.md`).
- Impressions, CTR, views, average view duration, subscribers gained, per platform; optional comments text.

## Outputs
- `references/{EPISODE}/{EPISODE}_analytics/review.md`: what happened, the single biggest fix, three things to keep, and a plan for the next episode.
- `references/episode-log.csv` updated (platforms_posted, post_date, notes).

## Prompt
```text
Review the performance of {EPISODE}. I have put the data in references/{EPISODE}/{EPISODE}_analytics/. Follow CLAUDE.md and use the yt-retention skill.

Verify first: list the files in that folder. Say which metrics are missing. Never invent a number; ask me for it.

1. Retention: .\.venv\Scripts\python.exe .claude\skills\yt-retention\retention.py references\{EPISODE}\{EPISODE}_analytics\retention.csv --duration {SECONDS} --transcript transcripts\{EPISODE}_voiceover.srt
   Name the hook leak (first 30 seconds for long-form; the first seconds for Shorts), the cliffs (what was said or shown at each), and the slide.
2. Shorts: interpret viewed vs swiped away and average view duration for THIS video only; compare with my other videos from references/episode-log.csv, not with outside benchmarks.
3. Packaging: compare CTR and impressions of the thumbnail/title; only if I tested variants, say which won and by how much.
4. Hook: score the actual opening line with hookscore.py and tell me what the retention curve says about it.
5. Patterns: using all episodes in episode-log.csv, list what repeats in the best-performing ones (hook type, length, topic, voice, upload time) and what repeats in the worst. Say how many videos the pattern rests on (under 5 is a hunch, not a finding).
6. Write references/{EPISODE}/{EPISODE}_analytics/review.md: the ONE biggest fix, three things to keep, what not to change yet, and a concrete brief for the next episode (hook, length, shots to cut or add).
7. Draft replies to the top 10 comments with yt-comment (nothing is posted).
Update references/episode-log.csv with the platforms, date and a one-line result. Finish with the question: ship the plan, or change it?
```

## Reading the numbers
| Format | What matters most |
|---|---|
| Shorts | viewed vs swiped away, average view duration, completion, shares |
| Long-form | click-through rate, first 30 seconds retention, average view duration, returning viewers |
| Both | satisfaction signals (likes, comments, shares), subscribers gained per view |

Compare each result with **your own previous videos**; sample sizes are small, so avoid conclusions from one video.
