# DIETCOKE Hub (Final Clean Modular Build)

Built cleanly by combining:
- **Jamun UI Extract** (`TopCapsule` island, `Welcome, <DisplayName>` -> clock transition, shimmer `UIStroke`, `MainGUI` positioned below the top pill with zero overlap, `MinimizedCapsule`, `Home` card layout with Discord `https://discord.gg/AJkXtHgY9v`)
- **Zero-Delay Animation Copy Bridge** (`modules/animcopy.lua` hooks into `anim_copy.lua` / `_G.AnimCopySys`)
- **Clean Engine** (`modules/engine.lua` replaces all missing weld globals and avoids `Zeneternity.lua`'s infinite-loop defects)

## Repo Layout (`freshen6xy-star/DietCoke`)
- `main.lua` — cache-busted loader
- `banner.jpg` — drift car background (place in repo root)
- `modules/config.lua` — brand, Discord, banner hooks, colors
- `modules/state.lua` — shared runtime state & weld offsets
- `modules/engine.lua` — smart player pick, `RenderStepped` attach/weld, custom speed, fly, noclip, protection, `;` chat commands
- `modules/animcopy.lua` — clean bridge for zero-delay Animation Copy (optional remote or local `_G.AnimCopySys`)
- `modules/ui.lua` — complete UI builder with zero overlap between `TopCapsule` and `MainGUI`

## Executor Loader
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/main.lua?t=" .. tostring(os.time()), true))()
```
