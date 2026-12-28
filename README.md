# DIETCOKE Hub (Jamun Full UI Extract — Rebranded & Modular v2)

Rebranded from the **JAMUN** UI extract (`message.txt`) to **DIETCOKE**, keeping the `TopCapsule` island, `Welcome, <DisplayName>` -> clock transition, shimmer `UIStroke`, `MainGUI` panel, `MinimizedCapsule`, `Home` card layout (with Discord `https://discord.gg/AJkXtHgY9v`), `Target` weld/copy-anim/Y-offset/nearest-target system, `Character` move/fly/protection, `Chat` spammer, and drift-car background hook (`62988_3.jpg`).

## Files
- `main.lua` — standalone-safe bootstrap + module loader
- `modules/config.lua` — brand, Discord link, drift-car banner/asset hooks, colors
- `modules/state.lua` — shared runtime state & smart target helpers
- `modules/ui.lua` — `TopCapsule` + `MainGUI` + `MinimizedCapsule` + `Home` + `Target` + `Character` + `Chat` + `Commands` + `Visual` UI builders
- `modules/engine.lua` — smart player pick (`jamun` -> `BBZ_JAMUN`), fast attach/weld loops, custom speed, fly, protection, `;` chat commands
