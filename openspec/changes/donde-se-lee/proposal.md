## Why

Read on 2026-12-27 in a whole run drawn picture by picture on the day's main, and by another reader on the storm key. Three sentences are true where they were written and not where they are read:

- "La vieja de al lao diría: «¡Toma agua, que el sol no perdona!»" is said as thirst drops, and in that run it came out on the raft at midnight.
- "¡Ahí 'tá el ciclón! Y yo, por una vez, a cubierto y a tiempo" is said in a pit dug on the beach, which the storm's own sea fills a moment later. The goal already sends the player out of such a pit.
- The ending *Solo.* tells its story to one "tú" ("Tú no te quedas", "Caminas por la arena") and closes with "Pisamos arena": nobody else is on that beach.

## What Changes

- The neighbour's thirst line says something that holds at any hour: "¡Toma agua, que pareces una galleta de soda!"
- Whoever stands in a pit or a back room that the surge will take is told to get inside, as in the open. A roof on the shore still counts: the water comes in and the roof stays.
- *Solo* says "Pisas arena", in its three ways. The endings that several land in keep "Pisamos".
- The window that calls back a player who left the keyboard ended in "in 27 s." with the "s." alone on a row of its own (seen in two real windows). The seconds now stand in the middle: "Touch anything, or in 27 s you'll be carried over."

No number of the game moves.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "Telling the hurricane", "Under cover where the sea stays out".
- `npcs-dialogue`: a new requirement, "What falls at any hour names no sun".
- `endings-progression`: a new requirement beside "Epilogue lines", "A lone landing is told as one".

## Impact

- `game/scenes/ui/hurricane_watch.gd`; `game/resources/dialogue/meter_voices.tres`, `ending_solo.tres`; `game/resources/hud_text.tres`; `docs/GAME_DESIGN.md`.
- Tests: `test_donde_se_lee_solo.gd` (one player, offline); `test_los_finales.gd`, `test_los_finales_solo.gd` and `test_el_trato_solo.gd`, which quote the ending.
