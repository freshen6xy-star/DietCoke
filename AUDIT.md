# Diet Coke source integration audit

## Completed in this package
- Added the complete supplied 16,298-line UI extract as `source/DietCoke_Full_UI_Extract.lua`.
- Replaced visible JAMUN product branding with DIET COKE in the extracted source.
- Preserved the repository's existing `banner.jpg` byte-for-byte.
- Kept the original modular repository files and folder layout.
- Updated the full extract's background image loader to use the repository's car-drift `banner.jpg`.

## Static findings (not runtime tested)

- `applyWeldPreset` definition: NOT FOUND
- `switchWeld` definition: NOT FOUND
- `stopWeld` definition: NOT FOUND
- `WELD_PRESETS` definition: NOT FOUND
- `_G.__jamunGetNearestPlayer` definition: NOT FOUND
- `_G.__jamunSwitchWeld` definition: NOT FOUND
- `_G.__jamunStopWeld` definition: NOT FOUND

The weld UI calls functions that are not defined in the supplied extract. The full UI extract is therefore not a standalone working implementation. The modular `main.lua` remains the active entry point and does not automatically execute the extracted 16k-line UI.

## Safety and compatibility
- This package preserves source and UI assets; it does not add code to manipulate other players or bypass Roblox protections.
- Executor-only APIs and runtime-specific dependencies may not work in Roblox Studio or every executor.
- No Roblox runtime test was possible in this environment.

## Banner integrity
- SHA-256: `8c9c56820d07ce9c1a541b34a86b1e8b6b17a8427c5d7d96a79ff1ed51c9d495`
- The hash was checked before and after packaging; the banner bytes are unchanged.
