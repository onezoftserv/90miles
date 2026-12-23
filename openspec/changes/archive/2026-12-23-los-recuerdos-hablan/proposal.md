## Why

Two of the first keepsakes a player opens work without ever showing it. A gull that would have robbed them looks elsewhere, and a rock takes less off the raft: nothing on the screen says it was the feather or the knot. The third, the piece of map, shows a way off with the same hint as one the player found themselves. A reward for an earlier run that cannot be seen helping is no reason to play the next one.

## What Changes

- The Pluma de galleguito, the Nudo del pescador and the Pedazo de mapa each say one line the first time in a run they do their work, on the notice row, to whoever carries them.
- The words are the keepsake's own data, in Spanish and English. A keepsake whose work shows by itself, or never stops, has none.

## Impact

- Specs: `endings-progression`.
- Code: `keepsake_data.gd` (two fields), `player.gd`, `recuerdos.gd`, `creature_world.gd`, `swoop_steal.gd`, `perch_ride.gd`, `crossing.gd`, its two threat scripts, `island_routes.gd`, `coop_session.gd` (one message to the owner), `run_hud.gd`, `run_snapshot.gd`.
- What the keepsakes do does not change, nor any number or roll.
