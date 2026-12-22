# DietCoke Hub (Red Edition, No Admin)

Modular Roblox client hub structured for clean maintenance and a single `Heartbeat` loop.

## Structure
- `config.lua` — Red theme, brand (`DietCoke`), Discord link (`https://discord.gg/AJkXtHgY9v`), prefix (`;`)
- `core/state.lua` — Shared state, player/root lookups, anti-filter chat sender, cleanup helpers
- `core/commands.lua` — `;` command registry (no admin commands)
- `modules/motion.lua` — Noclip, Fly (`BodyVelocity`/`BodyGyro`), Anti-Sit, Fling
- `modules/social.lua` — Target align (`Facebang`, `Backshots`, `Backpack`), Orbit, Follow, Copy/Mimic, Spin
- `modules/visuals.lua` — FPS/Ping/Players telemetry formatter
- `ui/window.lua` — Cached tabs/sub-tabs, mobile `UIScale`, right-side Red `NEAR • DC` pill, command bar
- `main.lua` — Entrypoint + single scheduler

## Deploy (GitHub)
1. Upload the contents of `DietCoke_Hub/` to `freshen6xy-star/DietCoke` (`main` branch).
2. Run in executor:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/main.lua"))()
```
