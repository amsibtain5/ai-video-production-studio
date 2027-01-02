# Style bible — TEMPLATE (fill in once per channel)

Every `[FILL IN: ...]` is a placeholder. Fill the file in once, then paste the relevant lines into every Flow prompt. Consistency across clips is what makes a channel look intentional. A finished example (from another project) is in `examples/style-bible.sample-channel.md`; copy its structure, not its content.

**Prompt rules come first:** `image-video-rules.md` decides how every prompt is written; this file adds the channel's own details (full order in `README.md`).

## Channel look
- Overall style: [FILL IN: genre and mood, e.g. "cinematic, moody short stories" / "bright explainer" / "documentary"]
- Colour palette: [FILL IN: 3 to 5 colours or words, e.g. "warm sunset oranges, deep teal shadows"]
- Lighting: [FILL IN: e.g. "soft window light", "night, neon signs", "golden hour"]
- Camera language: [FILL IN: e.g. "slow push-ins, low angles, shallow depth of field"; vocabulary in `cinematography-guide.md`]
- Aspect ratio generated: [FILL IN: 9:16 for Shorts/TikTok/Reels, or 16:9 for widescreen]. Generate at the ratio you publish: cropping 9:16 out of a 16:9 clip throws away about two thirds of the picture.
- Typical clip length: [FILL IN: 4, 6 or 8 seconds, depending on the Flow model]

## Recurring characters / objects
Describe each in the same words every time (age, build, hair, clothes, distinguishing marks). Reuse the exact sentence.

- Character 1: **[FILL IN: name, then one sentence: who or what it is, build, colours, clothing or surface, distinguishing marks]**
  - Reference images (create once in Google Flow, then attach to every shot with this character): `@[name]_front`, `@[name]_three-quarter`, `@[name]_face`
  - Prompts refer to the character by these @ images instead of repeating the sentence above. The sentence is the master description: it made the images, and it is the fallback if images cannot be attached.
- Character 2: [FILL IN, or "none yet". Fewer characters with faces means less drift between clips]
- Key prop / location: [FILL IN: the recurring setting or object, if any]

## Things to avoid
- Readable on-screen text or signs (AI text comes out garbled; add words as overlays in editing)
- Logos and real brands, real people
- [FILL IN: anything else that breaks your look, e.g. "extra characters", "crowd faces"]
- Music and speech inside the clip (added in editing)

## Audio
- Voice / narration style: [FILL IN: see `brand-kit/voice.md`; generated or recorded separately and added in editing]
- Music mood: [FILL IN: e.g. "soft, slow, hopeful"] (CC0 only; see `sfx`)
- Sound effects to add in editing: [FILL IN: sounds your story needs]
