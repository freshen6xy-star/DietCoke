# DIETCOKE Hub v3 (Compact Jamun-Style Modular Build)

Fixed mobile touch responsiveness, compact `316x340` Jamun-style panel, high `ZIndex` top-pill buttons, clean white-glow borders, drift-car `banner.jpg` background, and full working module commands.

## Repo Layout (`freshen6xy-star/DietCoke`)
- `main.lua` — cache-busted loader for `modules/`
- `banner.jpg` — drift car background (keep in repo root)
- `modules/config.lua` — brand, Discord (`https://discord.gg/AJkXtHgY9v`), banner hooks, colors, swatches
- `modules/state.lua` — shared runtime state & weld offsets
- `modules/engine.lua` — smart target pick (`jamun` -> `BBZ_JAMUN`), fast `RenderStepped` attach/weld, spin, orbit, fling, custom speed, mobile/PC fly, noclip, protection, `;` chat commands
- `modules/animcopy.lua` — bridge for standalone `_G.AnimCopySys`
- `modules/ui.lua` — compact `TopCapsule` (tap fix with `ZIndex = 120` & `Active = true`), compact `MainGUI`, `MinimizedCapsule`, and all isolated module views

## Executor Loader
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/main.lua?t=" .. tostring(os.time()), true))()
```
