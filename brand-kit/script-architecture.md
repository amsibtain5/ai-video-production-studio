# Script Architecture: HOW / WHY / WOW Beats, Hooks & Cliffhangers

Use as a source for every video script (`prompts/02`, `/yt-script`), together with `brand-kit/voice.md`, `brand-kit/monetization-guardrails.md` and `brand-kit/compliance-audit-checklist.md`. Written for explainer/documentary channels; adapt the beat roles if your format differs.

## 1. Beat Roles (Tag Each Beat With [HOW], [WHY], or [WOW])
- **[WHY] (Underlying Reason & Constraint):** Explain why a system is designed a certain way, why a surface assumption or common guess falls short, or what physical/operational/regulatory constraint forces a trade-off. Keep it concrete—name the actual mechanism or bottleneck, not vague hand-waving.
- **[HOW] (Step-by-Step Mechanism):** Show how the system works in clear, cause-and-effect steps that translate cleanly into motion graphics (MG), diagrams, or Flow/B-roll shots. Keep sentences concise and natural for TTS narration.
- **[WOW] (Counterintuitive Payoff, Scale, or Near-Miss):** Deliver a moment that reframes what came before—such as a surprising number, a razor-thin margin, a hidden chain reaction, or a counterintuitive physical truth. Space WOW beats intentionally so they hit harder, and pair them with visual shifts or hard thresholds/numbers where supported by research.

## 2. Opening Hook Rules (First 5–30 Seconds)
- Start immediately in media res or with a sharp tension/question—no slow throat-clearing, greetings, or generic channel intros.
- Surface a clear mystery, counterintuitive claim, or real-world stake in the opening lines, then briefly preview the journey so the viewer knows what question will be answered.
- Ensure the spoken opening matches the visual hook and doesn't spoil the biggest payoff too early.

- **Review and score every hook with `prompts/02b-hook-review.md`;** below 80/100, rewrite before recording.
- **Length (owner's rule, 2026-12-31, long videos of any length):** the hook runs **30 seconds** (20 is fine, 40 is the hard limit), about 70 words at our narration speed. Title card at about 0:30, Part 1 starts by 0:40. Time it on the recorded narration before animating; if it is over, cut words, don't speed up the voice.
- **Don't answer the question early:** if the first line names the object, the big question must ask about something still hidden.
- **Read `brand-kit/thumbnail-hook-mindset.md` first:** open on a wide or striking picture, change pictures quickly, and reveal the object last.
- **Suspense test (owner's rule, 2026-12-22, every video):** the hook must make leaving feel like missing the answer. Before a script is approved, all six must be true:
  1. **First sentence, first 3 seconds:** a threat, an impossibility or a contradiction about something the viewer uses. Never a definition or a scene-setting line.
  2. **Personal stake by 0:10:** what happens to *you* if this fails.
  3. **One big question, asked aloud by 0:20,** that the video answers only in its last third.
  4. **Reject the obvious answers** by 0:30, without giving the real one.
  5. **A new image or a turn every 2-4 seconds,** the strongest visual of the episode first, and sound that builds and then drops out before the question.
  6. **A promise with a number, place or countdown** that stays on screen or comes back in every Part.
- Write **three different hooks** for each episode, score them with `/yt-script` (`hookscore.py`), read the winner aloud, and show the owner all three.
- **Every Part ends on an unanswered question** that the next Part opens with. Re-hook at about 25%, 50% and 75% of the running time.
- After upload, check first-30-second retention. If more than 25-30% leave, the next hook changes; note why in the episode audit.
- Suspense comes from true facts only: no fake danger, no promise the video does not keep (`content-policy.md`).

## 3. Mid-Script Cliffhangers & Open Loops (Retention Bridges)
- Plant open loops and mini-cliffhangers before section transitions or ad/pacing breaks so viewers feel compelled to stay for the next reveal (e.g., pointing to a hidden vulnerability, a looming limit, an apparent paradox, or an unresolved question answered in the next part).
- Pay off every major open loop you open—never dangle a cliffhanger and forget to resolve it.
- Keep transitions smooth so shifts between sections feel like progressive discovery rather than disconnected segments.

## How Claude applies this in every script
- Every beat line starts with its role: `**B12** [HOW] …`. The role tag is not narration (word counts exclude it).
- WOW beats: about one every 1–2 minutes (roughly every 8–15 beats), none in back-to-back beats except at the final payoff; each must carry a source ID.
- The script ends with a **Beat map** (count of HOW/WHY/WOW, WOW positions) and an **Open-loop table** (loop, beat opened, beat paid off). Every loop must have a payoff beat.
- **Cast & recurring sets:** the script ends with a cast table listing every person or set that must look the same in more than one shot. Columns: ID, Type, Who/what, Beats / shots, Look (for the sheet), Sheet needed?, Reference image. IDs come from the channel registry `brand-kit/characters/README.md` (C01… people, SET01… places); reuse an existing ID before making a new one. Tag them in the shot notes, e.g. `[ON SCREEN: FLOW S07 @C01 @SET01 …]`. People are fictional and generic (no real people, logos, company uniforms or badges) unless the channel has a defined main character. A one-off silhouette or crowd gets no ID.
- **Clip chains (continuous shots across 8-second Flow clips):** chain only where one camera move should carry across beats; everywhere else use hard cuts, MG or new angles. Mark chained shots in the ON SCREEN notes as `CHAIN A1`, `A2`, `A3` (max 3 clips per chain, then restart from the @SET reference image). Each chained shot states its **END FRAME**; the next shot's **START FRAME** repeats it word for word, with the same @IDs. Each chained beat is one clip (about 20 words) and ends on a full sentence, so the cut falls on a pause. Ends with a chain table (chain, beats, shots, hand-off frame).
- Hook check: mystery or stake in B01, journey preview by about 0:30, hook 30 seconds (40 at most), Part 1 by 0:40 (long form) or within 3 seconds (Shorts), the biggest payoff not given away in the opening.
- **Craft playbook:** apply `brand-kit/explainer-playbook.md` (suspense, curiosity, humour, motion-graphic variety, real B-roll share) and tick its checklist with the beat map.
