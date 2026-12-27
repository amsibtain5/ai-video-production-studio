# 01 · Video idea and research

**Purpose:** pick an idea backed by evidence (what already works in the niche), define the audience and the angle that makes it different.
**Stage:** 1 of 12 (idea and research).
**Skills and tools:** `/yt-viral` (`swipe.py`), `/yt-plan`, `tools\collect_viral_data.py`, `brand-kit\voice.md`.

## Inputs
- A niche or topic (one line), and optionally 2 or 3 competitor channel URLs.
- `brand-kit/voice.md` (audience, narrator, what the channel will not claim).
- Existing results, if any: `references/episode-log.csv`.

## Outputs
- `references/{EPISODE}/{EPISODE}_viral_data.json` (public titles, views, durations; no downloads).
- `references/{EPISODE}/{EPISODE}_research.md`: findings, audience, angle, objective, 3 ranked ideas.

## Prompt
```text
Research the idea for {EPISODE} in the niche "{NICHE}". Follow CLAUDE.md (run enable-local-tools.ps1 at the start of every PowerShell command).

1. Verify first: confirm brand-kit/voice.md exists and read it. If references/{EPISODE}/{EPISODE}_research.md already exists, stop and ask me before replacing it.
2. Collect public data only (no downloads, no logins):
   .\.venv\Scripts\python.exe tools\collect_viral_data.py --queries "{QUERY 1}" "{QUERY 2}" --out references\{EPISODE}\{EPISODE}_viral_data.json
3. Rank it with the yt-viral skill:
   $env:PYTHONUTF8='1'; .\.venv\Scripts\python.exe .claude\skills\yt-viral\swipe.py references\{EPISODE}\{EPISODE}_viral_data.json --min 2.0
4. Ignore tutorial channels and channels whose median is under 500 views (their multiples are meaningless). Say how many channels and videos were usable and how small the sample is.
5. Write references/{EPISODE}/{EPISODE}_research.md with: what the outliers share (one structural thing), who one viewer is, the angle that makes {EPISODE} different (not a copy of any channel), the objective, and 3 ranked ideas I could make this week with Google Flow. For each idea add the risk (crowded genre, policy, hard to generate).
6. Do not invent numbers. Mark anything that is your judgement as judgement.
End with the question: which idea do I pick?
```

## Check before moving on
- [ ] The JSON exists and the sample size is stated.
- [ ] The chosen idea is original (not a rewrite of one competitor video).
- [ ] The audience in the research matches `voice.md`.
