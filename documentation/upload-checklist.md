# YouTube Studio upload checklist (long video and Shorts)

Generic settings learned on the first upload (2026-12-18). The episode's own values live in `exports/EPxx/EPxx_upload_package.md`. Skills write; the owner uploads.

## Where to do what (rule, 2026-12-31)
**Upload everything from the laptop in YouTube Studio (studio.youtube.com), long videos and Shorts.** The phone is for checking, replying to comments and picking a cover frame as a backup. Every `exports/EPxx/EPxx_upload_package.md` must contain this section.

| Job | Where | Device |
|---|---|---|
| Upload the long video, title, description, tags, thumbnail, schedule | YouTube Studio in a browser | Laptop |
| Altered content: Yes, category, language, playlist | YouTube Studio | Laptop |
| Subtitles, end screen, cards | YouTube Studio | Laptop |
| Test & compare (thumbnails or titles) | YouTube Studio, **after the video is public** | Laptop only |
| Upload a Short with its custom 9:16 cover, Related video, schedule | YouTube Studio in a browser | Laptop |
| Short's cover when Studio shows no upload button | YouTube app: pick a frame | Phone (backup only) |
| Pin the first comment | YouTube Studio or the video page, signed in as the channel | Laptop or phone |
| Reply to comments, quick look at the numbers | YouTube Studio app | Phone |
| Watch the published video once, as a viewer sees it | YouTube app | Phone |
| Download the numbers (CSV) | YouTube Studio | Laptop |

- Shorts up to three minutes, vertical or square, can be uploaded in Studio on a computer; custom Shorts covers can only be added there, and the account must be verified (YouTube Help, checked 2026-12-31).
- Test & compare works on a computer only, needs advanced features, and is not available for Shorts or private videos. A scheduled video is private until it goes live, so start the test afterwards.
- Never move a video file through a chat app: it compresses the video.

## End screen and cards (rule, 2027-01-01)
Every `exports/EPxx/EPxx_upload_package.md` must contain a section with this name: the two short explanations below, a table with the exact values, and the steps.
**End screen:** clickable boxes over the last 5 to 20 seconds. They catch viewers who finished and send them to another video or to Subscribe. The drawn end card in our video is only a picture: nothing on it can be clicked until these elements are placed on top.
**Card:** a small teaser in the top right corner that appears at a moment you choose while the video plays. It links to another video when the talk touches that subject. Up to five per video; we use one or two, never in the hook.

**Table for every package:** end screen elements; start and end time (read from the finished video, when the drawn boxes are fully visible); which video goes in the WATCH NEXT frame; Subscribe position; card target, exact time and the spoken line it follows; card text (30 characters or fewer).

**Choosing**
- End screen: one video plus Subscribe, matching the drawn end card. Pick the video that best continues the subject; "Best for viewer" is the fallback. The last 5 to 20 seconds only; the video must be at least 25 seconds long and not made for kids.
- Card: put it right after a line that touches the other video's subject, past the middle of the video if possible, because it can lead viewers away. Never in the hook, on a key reveal or during the end screen (YouTube hides card teasers there).
- Only link to a public video. With one upload, keep Subscribe only.

**When a new episode goes public:** go back to the previous episode, set its end screen video and a card to the new one, and update both packages.
**Check:** tap both links on the phone after publishing.
**Shorts:** no end screen or cards; use Related video.
Source: YouTube Help, end screens (answer/6388789) and info cards (answer/6140493), checked 2027-01-01.

## Once per channel
- Video watermark: Studio → Customization → Branding → Video watermark. A 150×150 PNG (under 1 MB) made from the profile logo; display time Entire video. It is a subscribe button on desktop and TV; it does not affect recommendations.

## Before upload
- Upload from a **laptop in YouTube Studio (desktop browser)**. The upload device has no effect on reach, and only desktop Studio has Test & compare, chapters, end screens and every Details field.
- File: the final 1440p export (metadata stripped). Thumbnails: 1280×720, **under 2 MB**. Images generated elsewhere (e.g. ChatGPT) are often larger: resize them, check any map or label for accuracy, and log them in `assets/attributions.md`.

## Details
- Title, description (with chapters, sources, credits, hashtags), thumbnail or **Test & compare** (up to 3: the main thumbnail plus 2 options; same words if testing the picture only, otherwise make the looks clearly different).
- Audience: not made for kids. Altered or synthetic content: **Yes** when realistic AI scenes or an AI voice are used.
- Show more:
  - Paid promotion: No (unless sponsored). Tags: the package's list (under 500 characters).
  - Video language: the narration language and region (e.g. English (United States)). Caption certification: "This content has never aired on television in the U.S."
  - Recording date: blank (nothing was filmed on a date). Video location: the country of the main audience or subject (optional, small signal).
  - Education fields (Type, Academic system, Level, shown for the Education category): **leave blank**. Studio may pre-fill a random country; clear it.
  - Remixing: allow video and audio remixing (remixes link back to the video).
  - Comments: on, moderation Basic, sort by Top. Like count: owner's choice; hiding it does not affect recommendations.
- Monetization (only in YPP): on; mid-rolls placed manually at chapter breaks; ad-suitability answered honestly.

## Video elements
- Subtitles: upload the Whisper SRT "with timing" (optional when captions are burned in; helps search and translation).
- End screen: pick the template that matches the end card drawn in the video, move the elements to start when the end card starts, and align them to the drawn boxes with the playhead on the card. With only one upload, keep Subscribe only and add the video element later.
- Cards: one or two, chosen as in "End screen and cards" above.

## Visibility
- **Schedule** (not Public now): 2–4 PM US Eastern for a US/UK audience, entered in the uploader's own time zone (check the label under the date). Upload 3+ hours early so the 1440p version finishes processing. No premiere for a new channel.

## After publishing
- Post the pinned comment from the channel account (not a personal one) and pin it from its ⋮ menu; reply to early comments.
- Upload the Shorts after the long video is public, so it can be set as their **Related video**.
- Read analytics at 48 hours and 7 days: impressions click-through rate, average view duration, first 30 s retention. Don't change the title or thumbnail while a test runs.
- Test one thing at a time: thumbnails first, then titles with the winning thumbnail. Record each winner in the episode audit and `brand-kit/voice.md`.

## Shorts
- **Upload from the laptop** in YouTube Studio: Create → Upload videos → pick the file (changed 2026-12-31; it used to be the phone, only to pick the cover frame).
- **Cover:** upload a custom 9:16 image (2160x3840 JPG or PNG) in Studio on a computer: Content → Shorts → the Short → Thumbnail → Upload file → Save. It works on a published Short too, and the account must be verified (YouTube Help, checked December 2026). No such button? In the phone app pick a clear frame: a realistic close-up of an everyday object with a big two-line title works better than a drawing or chart, so build the first second of the Short as its cover. 
- On the upload pages: title, description, custom cover, audience "not made for kids", Visibility → Schedule.
- **In the same Details page** (Studio → Content → Shorts → the Short → Details): Related video = the long video; playlist; Show more → Altered or synthetic content (Yes for realistic AI), category, language, location, tags; Save.
- **Description:** hook line, "full story in the linked video", **one source** line, 3 hashtags. No credits list.
- **Tags:** optional and weak; 5–6 for spellings and names, no more.
- **Playlist:** one public playlist per series (long video first, then the Shorts in posting order) with a 1–2 sentence description in search words.
- No subtitles file (captions are burned in), no end screen, no cards.
- Schedule each Short for the time its audience is on their phones (a local evening or holiday for a regional story).