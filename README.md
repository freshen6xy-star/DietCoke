# DIET COKE Hub — Full UI Source Bundle

This bundle keeps the supplied car-drift banner and includes both the current modular Diet Coke build and the full extracted UI source.

## Files

- `main.lua` — entry point for the modular build.
- `modules/config.lua` — Diet Coke branding, Discord link, banner URL, colors and defaults.
- `modules/state.lua` — shared UI/runtime state.
- `modules/engine.lua` — the engine currently used by the modular build.
- `modules/ui.lua` — the active modular UI builder.
- `banner.jpg` — your original car-drift banner. This file is preserved unchanged.
- `source/DietCoke_Full_UI_Extract.lua` — the complete 16k-line UI extract from `message.txt`, rebranded to Diet Coke. Its panel background loader points to this repo's `banner.jpg`.

## Important compatibility note

The full extracted UI source is included as source, but it is an **extract**, not a self-contained runnable project. It references runtime globals/helpers and weld/reanimation functions that are not defined in `message.txt` or in the supplied modular repo. Therefore `main.lua` continues to load the modular build; it does not pretend the extracted UI can run standalone.

The modular build is the runnable entry point, subject to the target executor/runtime and remote module loading. Runtime behavior has not been tested in Roblox.

## GitHub upload

Upload the contents of this folder to the root of your `DietCoke` GitHub repository, preserving the `modules/` and `source/` folders. Keep `banner.jpg` at the repository root so the banner URL resolves.
