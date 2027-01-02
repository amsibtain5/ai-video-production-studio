# 02b · Hook review (rule for every hook)

**Purpose:** judge every opening hook honestly, rewrite it, and pick the strongest version before anything is recorded or animated.
**Applies to:** long videos and Shorts, every episode. From the owner, 2026-12-31.
**Stage:** right after the script draft (`02-script-generation.md`), and again on the finished opening before the final export.
**Output:** `references/{EPISODE}/{EPISODE}_hook_review.md` (Shorts: `{EPISODE}_shortN_hook_review.md`).

## How it fits with the other hook rules
- `brand-kit/monetization-guardrails.md` and `brand-kit/content-policy.md` come first (honesty), then `brand-kit/thumbnail-hook-mindset.md` (taste).
- `brand-kit/script-architecture.md` section 2 gives the length and the suspense test: 30 seconds, 40 at most, Part 1 by 0:40. Shorts: the hook is the first line.
- This file gives the review method and the score.

## Three gates (nothing passes without the owner's yes)
Lesson behind this: a hook was built and rendered before the thumbnail was chosen, and its faults were found only after the video was finished.

| Gate | When | What the owner approves | Blocked until then |
|---|---|---|---|
| **1. Opening lock** | After the script draft | Title, thumbnail idea (words and picture) and hook **together, on one page**, with this review and a score of 80 or more | Voice recording, clip prompts, motion graphics |
| **2. Hook preview** | After the hook is built | A preview of the first 40 seconds with voice and sound, checked against the list below | Building or rendering any other part |
| **3. Final check** | Before the final export | The finished opening next to the final title and thumbnails | Final export and upload |

- If the title or thumbnail idea changes after gate 1, redo the review before going on.
- Record each gate (date, score, the owner's answer) in `references/{EPISODE}/{EPISODE}_audit.md`. A gate that is missing counts as FAIL.
- Never explain a low score away. Fix the hook, or show the owner the score and ask.
- Report a problem when it is found, with its cost in time, even if the work is already done.

## Pass mark
- **80 or more:** may go to recording. **Below 80:** rewrite and score again. Don't raise a score to pass.
- Scores are a judgement, not data. When the retention graph is available, compare it with the review and note what the score missed.

## Shot check (before any clip prompt is shown to the owner)
Make one table row per shot: time, voice, picture, seconds on screen, **the question in the viewer's mind**. Then try to break it:
- [ ] **Skip test:** for every shot, "why would I leave here?" If a shot has no open question or shows nothing new, replace it.
- [ ] **Mute test:** the pictures alone tell the story: something goes wrong, something impossible happens, what causes it?
- [ ] **Change test:** something visibly changes in every shot, and no shot lasts more than 4 seconds before the title card.
- [ ] **Brightness test:** the opening is bright and colorful, readable on a phone in daylight. Night or darkness only when the story cannot work without it.
- [ ] **Footage test:** open every existing clip the plan relies on. Never write "we already have it" from memory.
- Tell the owner the weakest shot and the fix without being asked.

## Checks on the finished opening (all must be yes)
- [ ] The first 5 seconds continue the thumbnail's promise, in words and in picture.
- [ ] The hook asks the same question as the title.
- [ ] The answer is not named, shown or drawn before the question is asked, **including on the title card**.
- [ ] The most surprising idea arrives by 0:15.
- [ ] No more than about 8 seconds of drawings in a row; realistic clips carry the hook.
- [ ] No line or idea is said twice, and the words suit the target audience.
- [ ] Every claim has a source in the research file, with its limits kept ("in many towns").
- [ ] The first frame would stop someone who has just clicked that thumbnail.

## Prompt
```text
Act as an elite YouTube retention strategist, viral content analyst, documentary storytelling expert and professional script editor. Critically evaluate the opening hook of my YouTube documentary or Short.

CHANNEL: [FILL IN]
NICHE: [FILL IN]
TARGET AUDIENCE: [FILL IN]
OBJECTIVE: an exceptionally compelling opening that captures attention immediately, generates genuine curiosity, establishes an interesting question or conflict, and makes viewers want to continue watching.

Take the hook and surrounding script from references/{EPISODE}/{EPISODE}_script.md, the title and thumbnail from exports/{EPISODE}/{EPISODE}_upload_package.md, and the facts from references/{EPISODE}/{EPISODE}_research.md. If the video exists, look at its opening frames too. Format: {Long form / Short}.

Do not automatically praise my hook. Be brutally honest, analytical and evidence-driven. If it is weak, explain why and rewrite it.

1. HOOK EFFECTIVENESS ANALYSIS. Evaluate against ten criteria:
   1. Immediate attention: does the first sentence, or first 1-3 seconds, capture attention?
   2. Curiosity gap: does it make viewers want to discover something they do not know?
   3. Surprise factor: is there an unexpected, unusual or counterintuitive idea?
   4. Stakes and significance: does the viewer understand why it matters?
   5. Clarity: is it understandable at once, without explanation?
   6. Emotional engagement: tension, wonder, urgency, mystery or fascination?
   7. Specificity: concrete details, numbers, events or relatable situations, not generic statements?
   8. Audience relevance: would the intended audience find it interesting?
   9. Originality: does it avoid predictable documentary openings and overused phrases?
   10. Retention potential: is there enough unanswered curiosity to keep watching?

2. SCORE. Overall out of 100, plus a score for each criterion. Do not inflate.
   90-100 exceptional; 80-89 strong, minor improvements; 70-79 good, meaningful improvements possible; 60-69 average, substantial improvement needed; below 60 weak, rewrite.

3. WEAKNESSES. What works particularly well; what feels predictable or generic; which words or sentences reduce impact; whether it takes too long to reach its interesting point; whether it creates curiosity without a clear reason to care; whether there is a compelling reason to watch the next 30 seconds. Name the single biggest weakness that could make viewers leave.

4. THREE IMPROVED VERSIONS, each natural, conversational, concise and suitable for spoken narration:
   A. Maximum curiosity: an irresistible curiosity gap.
   B. High stakes and tension: urgency, danger, consequences or a surprising situation, without exaggerating facts.
   C. Unexpected discovery: an unusual or counterintuitive fact that changes how viewers understand an everyday system.

5. RECOMMEND THE BEST. Compare the original and all three on immediate attention, curiosity, clarity, emotional engagement, credibility and retention potential. Explain the choice. Do not choose a version simply because it sounds dramatic.

6. FIRST 30 SECONDS. Does the hook move naturally into what follows? Identify where curiosity is created, where the viewer gets a payoff, any unnecessary background, moments where attention could drop, and whether a new question opens before the main mystery is resolved. Recommend specific improvements.

7. HOOK AND PICTURES. For each important spoken line: what appears on screen, camera angle and shot type, the visual action, and whether a close-up, aerial, dramatic reveal or other shot works best. Say whether the first frame would stop a viewer from scrolling. The visuals must communicate the hook, not decorate the narration.

8. FINAL VERDICT. Original score; strongest revised hook; final recommended narration; recommended opening visual; biggest retention risk; three specific improvements.

RULES
- Be honest and critical. Do not invent facts, statistics or historical details.
- Do not exaggerate stakes, make misleading promises, or use clickbait the documentary cannot deliver.
- Avoid generic openings such as "Have you ever wondered..." unless there is a compelling reason.
- Prefer concrete, intriguing statements over lengthy introductions. Keep the language natural and easy to understand aloud.
- Judge the hook together with the title and thumbnail: all three must create one consistent expectation.
- The goal is not simply a dramatic opening. The goal is to make viewers genuinely interested enough to keep watching.
```
