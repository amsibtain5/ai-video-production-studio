---
name: openfilm
description: Edit or build a video in OpenFilm, the timeline editor in the browser that the owner and Claude share. Use when the owner asks for OpenFilm, wants to change a video by hand (trim, move, retype text), or wants to point at a moment and ask for a change. HyperFrames stays the default for the final render.
---

# openfilm

Installed locally (npm package `openfilm`, fixed version in `package.json`). Never use `npx openfilm@latest`, `npx skills add` or `openfilm update`: they fetch other versions or install elsewhere.

1. Start every command with `. .\enable-local-tools.ps1;` (the `openfilm` function keeps settings in `.tools\` and turns statistics off).
2. Read the manual before the first film of a session: `openfilm skill film`.
3. Work in its own folder, `projects/EPxx-slug-openfilm/`, on **copies** of the clips. Never open `raw/` or an existing HyperFrames project.
4. `openfilm open projects\EPxx-slug-openfilm` starts Studio and prints an address on this computer: open it in the built-in browser. The address contains a key, so do not publish it.
5. Check with `openfilm film look <seconds>`; render a file only when asked: `openfilm film render --workers 1` (this keeps memory use low).
6. Read `film.html` again right before each change: the owner may have edited it in Studio.
7. The project rules still apply: CC0 audio, logged assets, the shot and sound rules in `CLAUDE.md`, final file through `export-formats` (it strips metadata), then a check before it is called done.
8. Do not connect paid media services, enter keys, install community items or publish from OpenFilm without the owner's yes.
