## Why

Read on 2026-12-27 in a whole run drawn picture by picture on the day's main, and by another reader on the storm key. Five sentences are true where they were written and not where they are read:

- "La vieja de al lao diría: «¡Toma agua, que el sol no perdona!»" is said as thirst drops, and in that run it came out on the raft at midnight.
- "¡Ahí 'tá el ciclón! Y yo, por una vez, a cubierto y a tiempo" is said in a pit dug on the beach, which the storm's own sea fills a moment later. The goal already sends the player out of such a pit.
- The ending *Solo.* tells its story to one "tú" ("Tú no te quedas", "Caminas por la arena") and closes with "Pisamos arena": nobody else is on that beach.
- "¡Qué calorón! Hoy se suda hasta a la sombra" came out at sea under "Norte duro", with the whole sky grey.
- "¡Humo pa'l sur! Alguien prendió una candela en la punta" was read with the sign of the smoke on the screen, which stands for people and pointed east: two smokes, and the one drawn is not the one that brings the guards.

## What Changes

- The neighbour's thirst line and the ending of *Solo* ("Pisas arena", in its three ways) were mended the same day by the cold read (`la-ultima-lectura`, `letra-fresca`, `lo-que-acaba-de-pasar`), and its words are the ones kept. What this change adds is the rule for the next line that anybody writes, and a test that reads every one. The endings that several land in keep "Pisamos".
- Whoever stands in a pit or a back room that the surge will take is told to get inside, as in the open. A roof on the shore still counts: the water comes in and the roof stays.
- A day of heat that begins under a norte's clouds says so: "¡Qué bochorno! Nublao y to', hoy se suda hasta sin moverse."
- The stranger's fire is "¡Candela pa'l sur!", in its four ways, and the smoke is left to the sign. Where the guards are already on their way to it, the one line that says both goes on with "Es ajena, y la guardia ya va pa'llá", so that the word is not said twice.
- The window that calls back a player who left the keyboard ended in "in 27 s." with the "s." alone on a row of its own (seen in two real windows). The seconds now stand in the middle: "Touch anything, or in 27 s you'll be carried over."

No number of the game moves.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "Telling the hurricane", "Under cover where the sea stays out".
- `npcs-dialogue`: a new requirement, "What falls at any hour names no sun".
- `weather-daynight`: "The heat dome" is told in other words under a norte.
- `island-generation`: "Someone else's signal fire" is read as a fire and not as a smoke.
- `endings-progression`: a new requirement beside "Epilogue lines", "A lone landing is told as one".

## Impact

- `game/scenes/ui/hurricane_watch.gd`; `game/resources/hud_text.tres`; `game/scripts/data/weather_data.gd` (`clouded_line`), `game/resources/weather/caloron.tres`, `game/scenes/ui/weather_watch.gd`.
- Tests: `test_donde_se_lee_solo.gd` (one player, offline).
