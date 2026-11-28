# Cinematography guide for AI video prompts

How to write the `CAMERA:` line (and the lighting and lens words in `STYLE:`) of a clip prompt, so shots look directed instead of random. It is generic: it works for any channel, character or story. Pair it with `prompt-template.md` (the fields) and `style-bible.md` (your channel's look).

Terms below are standard film vocabulary. For model-specific behaviour, check Google's official [Veo prompt guide](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/video/video-gen-prompt-guide), because what a model understands changes with each version.

## The five rules
1. **One shot, one camera move.** An 8-second clip can hold one clear move (a push-in, a pan, a tracking shot). Two or more moves usually produce mush.
2. **Say shot size and angle first, then the move.** Put the framing near the start of the prompt: "Low-angle medium shot, slow push-in, ..." Models weigh early words more.
3. **Be concrete, not "cinematic".** "Shallow depth of field, backlit by a window, slow push-in" beats "cinematic, epic, stunning".
4. **Use speed words.** "slow", "gentle", "steady" avoid jerky motion. Say "locked-off" or "static" when you want no movement.
5. **Match camera to emotion** (see the table below), and change the framing from shot to shot so eight clips do not look identical.

## Shot sizes (how much of the subject is in frame)
| Size | What it shows | Good for |
|---|---|---|
| Extreme close-up | One detail: an eye, a hand, a texture | A hook, a key detail, tension |
| Close-up | Face or object, emotional focus | Feelings, reactions, the turning point |
| Medium close-up | Chest up | A character speaking or deciding |
| Medium shot | Waist up, body language visible | Action, everyday scenes |
| Full shot | Whole body, stance readable | Introducing a character, movement |
| Wide shot | Subject inside the place | Setting the scene, showing scale |
| Extreme wide | A tiny subject in a huge space | Loneliness, awe, an ending |

## Angles (where the camera sits)
| Angle | Feeling |
|---|---|
| Eye level | Natural, honest, grounded |
| Low angle (camera below, looking up) | Power, heroism, threat, awe |
| High angle (camera above, looking down) | Vulnerability, smallness, overview |
| Overhead / top-down | Pattern, layout, detachment |
| Over-the-shoulder | Relationship, pursuit, connection |
| Point of view (POV) | "I am there", suspense |
| Dutch (tilted) angle | Unease, instability. Use rarely. |

## Camera movements
| Move | Effect | Prompt wording |
|---|---|---|
| Static / locked-off | Calm, tension, observation | "locked-off camera, no movement" |
| Slow push-in | Focus, realization, rising emotion | "slow push-in toward the face" |
| Pull-back | Isolation, reveal of context | "slow pull-back revealing the room" |
| Pan (left/right) | Follow or reveal across a scene | "slow pan left across the street" |
| Tilt (up/down) | Reveal height, scale | "tilt up from the shoes to the face" |
| Tracking / follow | Move with the subject | "tracking shot beside the walking character" |
| Dolly (sideways) | Smooth spatial discovery | "gentle dolly right past the shelves" |
| Crane / rise | Release, scale, ending | "camera rises above the rooftop" |
| Orbit | Draws attention to the subject | "slow orbit around the character" |
| Handheld | Urgency, intimacy, realism | "handheld, slight natural shake" |

## Lens and focus
- **Wide lens (24 mm feel):** more of the room, strong depth, slight distortion at the edges. Use for places and movement.
- **Normal lens (35 to 50 mm feel):** natural perspective. The safe default.
- **Telephoto (85 mm and up):** compressed background, intimate portraits.
- **Macro:** extreme close detail of small objects.
- **Shallow depth of field:** sharp subject, soft blurred background (focus on one thing). **Deep focus:** everything sharp (a place tells the story).
- **Rack focus:** focus shifts from one subject to another during the shot.

## Lighting
| Term | Look |
|---|---|
| Natural / soft window light | Gentle, realistic |
| Golden hour | Warm low sun, long shadows |
| Backlit / silhouette | Glowing edges, mystery |
| Low key | Dark, high contrast, moody |
| High key | Bright, low contrast, light mood |
| Practical lights | Lamps, screens, signs visible in the scene |
| Neon / coloured gels | Stylised city or sci-fi look |
| Overcast, flat | Quiet, sad, documentary |

Keep one lighting direction per scene. If shot 2 is lit from the left, shot 3 in the same place should be too.

## Colour and texture
Name a palette once in `style-bible.md` ("deep blue shadows with warm amber accents") and reuse it word for word. Add film texture only if you want it ("fine film grain", "soft halation").

## Composition for vertical (9:16)
- Put the subject in the **centre third** and slightly above the middle, so captions and app buttons do not cover it. The top 15% and the bottom 25% of a Shorts, TikTok or Reels frame are covered by app UI.
- Vertical frames suit **tall subjects**: standing people, doorways, towers, staircases, rain falling. Wide empty landscapes lose their power.
- Leave **headroom** for a title or caption, and avoid putting key action at the very edges.
- Useful framing words: "centered symmetrical framing", "subject in the centre third", "negative space above", "leading lines toward the subject", "foreground element in the frame".

## Matching camera to the story beat
| Beat in an 8-shot short | Typical camera | Why |
|---|---|---|
| 1 Hook | Extreme close-up or striking wide, with a push-in | Needs a strong image in 2 seconds |
| 2 Setup | Wide or full shot, static or slow pan | Shows who and where |
| 3 Problem | Medium shot, handheld or slow push-in | Builds pressure |
| 4 Escalation | Tracking or low angle | Raises energy |
| 5 Turn | Close-up, slow push-in | The decision or realization |
| 6 Action | Tracking, crane or handheld | Movement and payoff |
| 7 Payoff | Medium or wide, steady | Shows the result |
| 8 Close | Pull-back or crane up, wide | Release, a question left open |

## Keep shots consistent
- Same **lighting direction**, **colour palette** and **lens feel** inside a scene.
- Alternate sizes (wide, close, medium) so the edit has rhythm; do not make eight medium shots.
- Keep the character on the same side of the frame when they move in the same direction, so the cut does not look reversed.
- Say "same location, same time of day" when a scene continues.
- A character defined by `@` reference images stays defined only by them; camera words go in `CAMERA:`, never in the character description.

## Example CAMERA lines
```
CAMERA:  Extreme close-up of the eyes, slow push-in, shallow depth of field
CAMERA:  Wide shot from a low angle, locked-off, subject in the centre third
CAMERA:  Medium shot, tracking beside the character, smooth, steady
CAMERA:  Over-the-shoulder, slow dolly right, soft window light from the left
CAMERA:  Camera rises slowly above the rooftop, extreme wide, golden hour
CAMERA:  Handheld close-up, slight natural shake, practical light from a screen
```

## Common mistakes
- Two or more moves in one clip ("pan, then zoom, then orbit").
- Empty praise words ("cinematic masterpiece, epic, 8K") instead of concrete direction.
- Camera angle and lens that contradict each other ("extreme wide close-up").
- Asking for readable text, logos or exact brand details.
- Changing lighting direction or palette between shots of the same scene.
- Describing the camera in the AUDIO or AVOID fields instead of `CAMERA:`.
- Forgetting vertical framing: subject too wide or too close to the edges for 9:16.

## Quick check before you generate
- [ ] `CAMERA:` has shot size, angle and exactly one move.
- [ ] The framing differs from the previous shot, or there is a story reason to repeat it.
- [ ] Lighting and palette match the style bible.
- [ ] The subject sits inside the safe area for 9:16.
- [ ] The prompt asks for something one 8-second clip can show.
