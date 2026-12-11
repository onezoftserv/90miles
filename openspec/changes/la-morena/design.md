# Design: la-morena

## Shape

- `HiddenAmbush extends CreatureBrain`: states HIDDEN, RISE, SINK. `can_stand` allows only its nest cell. `on_struck` (from `la-pelea`) rises at the striker. `quarry` is the player it rose at; `bites` counts bites (tests).
- Data only otherwise: `morena.tres` uses existing fields (`windup_s`, `retreat_time_s`, `attack_range_tiles`, `damage`, `visibility = HIDDEN`, `drawn_shape`). Adding another ambusher (lionfish, sea snake, scorpion) is a new `.tres` with no code.
- `CreatureMood._draw_morena` reads the synced state name and windup; it changes nothing.

## Reference games

`reference/` cloned. Ideas only.

- **Don't Starve Together**: `prefabs/tentacle.lua` and `stategraphs/SGtentacle.lua` (read for ideas in the script mirror; wiki page *Tentacle*): hidden in the ground, it rises when a target comes within its attack distance, attacks on a period, and goes back down when the target leaves. Borrowed: hidden until near, rise, strike, retreat. Changed: one bite then a long retreat (a tentacle keeps swinging), because our players are fragile and alone more often; a drawn tell (the tentacle's is a ground ripple; ours are bubbles, always shown).
- **Brogue CE**: `src/brogue/Monsters.c` (eels are `MONST_RESTRICTED_TO_LIQUID` and `MONST_SUBMERGES`: they surface to bite and submerge again). Borrowed: it only strikes from its water and hides between bites.
- **Shattered Pixel Dungeon**: `actors/mobs/Piranha.java` (bound to water). Rejected: piranhas chase through water; a moray that chases would be a second shark.
- **DCSS**: ambush monsters that are `submerged` until the player is adjacent (`mon-behv.cc`). Agrees; nothing more taken.

## Risks

- The run bot wades the shallows and will be bitten now. The bot's numbers move; it is a real threat, so that is intended. The full-suite run checks the bot's own tests.
- Morays next to a landing beach could bite on arrival. Spawns are random among the matching shallows; a later rule could keep them off landing cells.
