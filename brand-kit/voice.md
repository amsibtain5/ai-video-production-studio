# voice.md — the channel's voice profile (TEMPLATE)

This file tells every `/yt-*` skill and prompt how the channel sounds. Every `[FILL IN: ...]` is a placeholder: replace it when you start a channel, then keep it stable. The technical lines (Kokoro voice, length rule) are working defaults you can keep. A finished example from another project is in `examples/voice.sample-channel.md`.

Choose one narrator type and delete the other:
- **AI narrator (no presenter):** all narration is a generated voice, labelled as AI.
- **Human presenter:** you record your own voice; describe your accent and style below.

## Who I am talking to
[FILL IN: one viewer: age range, country, platform and how they watch (sound on or off), what they like, what makes them stop scrolling.]

## How the narrator sounds
- **Character:** [FILL IN: 2 or 3 adjectives and a comparison, e.g. "calm, warm, like a friend explaining something quietly"]
- **Person and tense:** [FILL IN: e.g. "third person, past tense" or "first person, present"]
- **Sentences:** [FILL IN: e.g. "about 12 words or fewer, one idea each, plain words"]
- **Language and spelling:** [FILL IN: e.g. "US English" or "UK English"; list a few words to use or avoid]

## The voice (technical)
- **Engine:** Kokoro, run locally with `speak "text" --voice <voice> -o out.wav` (list voices with `speak --list`).
- **Voice:** [FILL IN: one voice for the whole channel, e.g. `af_heart` (American female), `am_adam` (American male), `bf_emma` (British female)]. Keep one voice so viewers recognize it. `af_`/`am_` are American, `bf_`/`bm_` British.
- **Speed:** 1.0. To slow the pace, cut words rather than slowing the voice.
- **Length rule:** one narration beat per shot. A shot of [FILL IN: clip length, e.g. 8] seconds fits about [FILL IN: e.g. 24] words.
- **After generating:** run Whisper on each line and confirm it says exactly what the script says.

## Writing for the ear
- Spell numbers out in the script ("forty", "nine years").
- No all-caps words, no acronyms, no parentheses.
- Use commas for tiny pauses and periods for full stops.
- Unusual names get a phonetic spelling in the script, then a check by ear.

## Words I never use
- Hype: unlock, game-changer, dive in, you won't believe, shocking, insane.
- AI-sounding filler: tapestry, delve, testament, in a world where.
- [FILL IN: your own banned words]
- Any promise the video does not keep.

## Words I do use
- [FILL IN: recurring phrases or motifs, and one signature close, e.g. "Follow for part two."]

## What I will not claim
- [FILL IN: e.g. "This is fiction, made with AI. No 'true story', no real people or brands."]
- No invented statistics or sources.
- Never imply AI footage is real. The AI label stays on every post.

## My format
- **Orientation and length:** [FILL IN: e.g. "vertical 9:16, 55 to 60 seconds, eight 8-second shots"]
- **Structure:** [FILL IN: e.g. "hook in the first two seconds, a turn by shot 2, payoff by shot 7, one ask at the end"]
- **Always on:** [FILL IN: e.g. "burned-in captions, an AI-generated badge, an end card"]
- **Thumbnail and title** are written as a pair (`/yt-package`).
- **Thumbnail testing:** keep one main thumbnail and add 2 options in YouTube "Test & compare" that look clearly different (for example a map, a face, a split scene). Generate base images with no text, add the text locally in an OFL font, and lint each pair with `title.py`. A face must be a fictional figure who appears in the video, never a real person; maps come from licensed data, never AI-drawn.

## Examples
**Good** (write 1 to 2 lines you like, in the voice above):
> [FILL IN]

**Wrong for this channel** (too long, too flat or off-voice):
> [FILL IN]

## Before generating a voice
1. The line fits its shot (see the length rule).
2. It uses the spelling and words chosen above.
3. Numbers are spelled out, with no all-caps.
4. It sounds like the narrator above, not like a trailer.
