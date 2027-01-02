# 08 · Motion graphics, captions and overlays

**Purpose:** design animated captions, badges, title or end cards and transitions in HyperFrames, safely inside the platform UI.
**Stage:** 8 of 12 (part of editing).
**Skills and tools:** `/hyperframes` (contract, `references/captions.md`, `motion.md`), `/hyperframes-registry` (ready-made blocks: `npx hyperframes catalog --query ...`, `npx hyperframes add <name>`), `/motion-design` (timing and easing), `npx hyperframes check`, `snapshot`.

## Inputs
- **Gate:** the opening lock is approved (`02b-hook-review.md`). Build the hook first and get the owner's yes on its preview before starting any other part.
- The HyperFrames project `projects/{EPISODE}-{SLUG}/` with clips and narration.
- Caption text and timing (from the script and `assets/voice/whisper/*.json`).
- Brand elements in `brand-kit/` (logo, colors, fonts); caption style from `brand-kit/voice.md` (readable, on all videos).

## Outputs
- Scene files in `projects/{EPISODE}-{SLUG}/compositions/` (`captions.html`, `overlays.html`, others).
- A `check` report with zero errors and snapshot frames you have looked at.

## Prompt
```text
Design the motion graphics for {EPISODE} in projects/{EPISODE}-{SLUG}/. Read the hyperframes skill first, then its references captions.md and motion.md, and the motion-design skill.

Verify first: the project builds (npx hyperframes check --json) before you change anything; list the existing compositions/ files and ask before replacing any.

Design brief:
- Captions: one phrase at a time, 4 to 6 words, bold, high contrast, timed to the narration (use the Whisper word timings), key words in the accent color. Keep all text inside the safe area: y 288 to 1248, and x 120 to 780 for text that sits between y 840 and 1248 (TikTok/Reels/Shorts UI).
- A small "AI-GENERATED STORY" badge for the first 3 seconds. Opening frame must already carry the hook.
- An end card for the final call to action, held still for at least 2 seconds.
- Transitions with a cause (dip-to-dark at cuts); no effect that is not tied to something on screen.
- Before hand-building any named effect (caption style, transition, lower third), search the registry: npx hyperframes catalog --query "<effect>" --json, and install with npx hyperframes add <name>.
- No CSS filters on footage (use hyperframes media-treatment if footage needs a grade).

After editing: npx hyperframes check --json (zero errors, weigh warnings), then npx hyperframes snapshot --at <times> and view the frames (start, a caption mid-reveal, a cut, the end card). Describe what you see. Do not render until I approve.
```

## Rules
| Topic | Rule |
|---|---|
| Safe area (1080x1920 layout units; Shorts render at 1440x2560, scale x1.333) | Nothing in the top 288 px; nothing below y 1248; right limit x 780 between y 840 and 1248 |
| Caption length | 4 to 6 words per phrase; one phrase visible at a time |
| Motion | Arrive slow, leave clean; no looping pulses; a landed title stays still |
| Sound | Visual events can carry a short SFX; see prompt 09 |
| Memory | Render with `--workers 1` on a low-memory PC |

## Check before moving on
- [ ] `check` has zero errors; frames show no overlapping or clipped text.
- [ ] Captions match what the narrator says.
