# Character & recurring-set registry

Channel-wide IDs for anything that must look the same across shots and episodes. Scripts list the ones they use in their **Cast & recurring sets** table (`brand-kit/script-architecture.md`) and tag shots with `@ID`. Flow prompts attach the reference image in the SUBJECT line.

**Your step:** generate the images in Google Flow with the prompts in `reference-prompts.md`, one sheet for each row marked "Yes", and save it here as `<ID>_<name>.png` or `.jpg` (16:9, plain background for people; one wide establishing view for sets). Reuse an ID before adding a new one.

**Rules** (`brand-kit/monetization-guardrails.md`): every person is fictional and generic unless the channel has its own defined main character; no real people or lookalikes, no logos, company uniforms, badges or brand names; people appear only when the shot needs them.

**Per episode:** each episode folder has `references/EPxx/EPxx_characters.md` with the IDs that episode uses, the shots they appear in and their image prompts copied from `reference-prompts.md`. This registry and `reference-prompts.md` stay the master: change them first, then the episode file.

**IDs:** `C01`, `C02`… for people (or a body part such as a hand); `SET01`, `SET02`… for places. A one-off silhouette or crowd gets no ID.

| ID | Type | Name | Look | Sheet | File | First used |
|---|---|---|---|---|---|---|
| C01 | Person | `[FILL IN: e.g. control-room operator]` | `[FILL IN: age range, build, hair, plain clothes, no logos; which angles the video shows]` | **Yes** | `C01_<name>.png` | EP01 |
| SET01 | Place | `[FILL IN: e.g. control room]` | `[FILL IN: layout, key objects, light, palette; nothing that reads as a real company or place]` | **Yes** | `SET01_<name>.png` | EP01 |
