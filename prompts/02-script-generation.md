# 02 · Script generation

**Purpose:** turn the chosen idea into a short spoken script with a scored hook, one beat per shot.
**Stage:** 2 of 12 (content and script).
**Skills and tools:** `/yt-script` (`hookscore.py`), `/yt-package`, `brand-kit\voice.md`.

## Inputs
- The chosen idea from `references/{EPISODE}/{EPISODE}_research.md`.
- `brand-kit/voice.md` (narrator rules: US English, short sentences, 24 words per beat or fewer).
- `brand-kit/script-architecture.md` (tag every beat [HOW]/[WHY]/[WOW], hook rules, open loops with payoffs; end with a beat map, loop table and a Cast & recurring sets table using IDs from `brand-kit/characters/README.md`; tag shots `@ID`).
- Target length (default about 55 to 60 seconds, 8 beats of about 8 seconds).

## Outputs
- `references/{EPISODE}/{EPISODE}_script.md`: scored hooks, spoken script (one beat per shot), runtime estimate, on-screen notes.
- `references/{EPISODE}/{EPISODE}_brief.md` filled in (create it with `.\scripts\new-episode.ps1 -Episode {EPISODE}` if missing).

## Prompt
```text
Write the script for {EPISODE}: "{IDEA}". Use the yt-script skill and read brand-kit/voice.md first.

Verify first: references/{EPISODE}/{EPISODE}_research.md must exist; if references/{EPISODE}/{EPISODE}_script.md already exists, ask me before overwriting it.

Rules:
- {N} beats, one per 8-second shot, each narration line 24 words or fewer, US English, short plain sentences, numbers spelled out.
- Hook starts in the first 2 seconds; in long videos it runs 30 seconds (40 at most) and Part 1 starts by 0:40. Write FIVE hook options, score them with hookscore.py
  (.\.venv\Scripts\python.exe .claude\skills\yt-script\hookscore.py <hooks.txt>), keep the top two with their scores.
  Stories score low on that tool by design (it rewards advice hooks), so also say which hook creates the strongest question in the first second.
- Then review the chosen hook with prompts/02b-hook-review.md; it needs 80/100 before recording.
- A turn by beat 2, the payoff by beat {N-1}, a single ask at the end. No channel intro, no "before we start".
- Never invent statistics or sources; story numbers are fiction and must be labelled as such.
- Mark every beat with [ON SCREEN: ...].
- Apply brand-kit/explainer-playbook.md and tick its checklist under the beat map.
- End with a Sound design section: the SFX palette (have / get) and a cue sheet per key beat, following the sound-design line in CLAUDE.md.
Save to references/{EPISODE}/{EPISODE}_script.md. Count the narration words with a command and report the runtime at 150 words per minute.
End with: ship it, or change it?
```

## Check before moving on
- [ ] Every narration line fits its shot (24 words or fewer).
- [ ] Hook scores are shown and the choice is explained.
- [ ] Nothing in the script claims to be real or true (see `voice.md`).
