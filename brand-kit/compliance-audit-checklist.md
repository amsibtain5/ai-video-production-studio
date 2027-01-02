# Pre-Render & Pre-Upload Compliance Checklist (Episode Audit)

Companion to `brand-kit/monetization-guardrails.md` and `brand-kit/content-policy.md`.

**When:** run on every episode (1) after the script is approved, (2) again after the shot table and asset list exist, before the final render, and (3) on the upload metadata before publishing.
**Output:** `references/EPxx/EPxx_audit.md`, one row per item: PASS / REVIEW / FAIL / NOT YET (input doesn't exist yet), with the exact beat or shot ID (e.g. B16, S05) for every REVIEW or FAIL, and a fix list. No render or upload while any item is FAIL.

## 0. Opening gates (title, thumbnail and hook)
Details: `prompts/02b-hook-review.md`. A missing gate is a FAIL.
- [ ] **Gate 1, opening lock:** Did the owner approve the title, thumbnail idea and hook together, with a hook score of 80 or more, before the voice was recorded?
- [ ] **Gate 2, hook preview:** Did the owner approve the preview of the first 40 seconds before the other parts were built?
- [ ] **Gate 3, final check:** Does the finished opening still match the final title and every thumbnail in the test, with the answer hidden, including on the title card?

## 1. Script & editorial originality (inauthentic / reused content check)
- [ ] **Distinct Episode Arc:** Does this episode present an original investigation, unique narrative arc, and custom explanation rather than a generic, mass-produced template?
- [ ] **Deep-Answer Value:** Does the script move beyond surface summaries to answer specific "why" and "how" questions with verified mechanisms, trade-offs, and constraints?
- [ ] **Human Authorship Signals:** Is AI used purely as a production tool (visuals, diagrams, voiceover) supporting human-directed research, structure, and editorial insight?
- [ ] **No Sensitive-Domain AI Persona:** Does the script avoid presenting an AI voice/persona as an advisor or authority on medical/health, legal, financial/investment, or sensitive political topics?
- [ ] **Fact & Source Traceability:** Does every technical number, historical date, and system claim map to a verified source ID (e.g., [S1], [S2]) in the episode research file, with zero invented figures?

## 2. Asset licensing & B-roll clearance
- [ ] **Shot List Completeness:** Are all shot IDs (FLOW, MG, BROLL) numbered consistently with zero orphan, missing, or unresolved "A or B" placeholders?
- [ ] **Commercial License Proof:** For every BROLL clip, music track, and sound effect, is the source platform, URL/ID, and commercial license documented and explicitly approved before download?
- [ ] **Zero Unauthorized Third-Party Media:** Are there zero unedited clips, social media reposts, news broadcasts, or copyrighted audio tracks included without documented rights and substantive transformation?
- [ ] **Visual Brand & Text Safety:** Are on-screen numbers, labels, and persistent badges free of overlap, mobile safe-zone clipping, or misleading visual claims?

## 3. YouTube Studio "AI use" disclosure & upload settings
- [ ] **Photorealistic Synthetic Media Audit:** Check every Flow / Veo clip in the final cut:
  - Does any AI-generated or altered clip look photorealistic (a realistic place, person, event or scene a viewer could mistake for real footage)?
  - If YES → Mark YouTube Studio Attributes > "AI use" = YES (disclosing realistic AI content does not reduce reach or monetization eligibility, whereas omitting disclosure on realistic scenes risks automatic labeling or enforcement).
  - If NO (only stylized/animated diagrams, maps, TTS narration, or script assistance) → Mark "AI use" = NO.
- [ ] **Metadata & Packaging Integrity:** Do the title, thumbnail, description, and chapters accurately reflect the video content without clickbait fabrication, impersonation, or deceptive claims?
- [ ] **Community Guidelines & Advertiser Check:** Is the episode free of dangerous instructions, graphic distress, hate/harassment, or policy-sensitive imagery?
