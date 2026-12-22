## Context

`InteractionPicker.REACH_PX` was 16 px, one tile, compared with the distance between the player's position and the thing's. The prompt, the host's hold and every "beside it" check read it or `PlayerBody.HOLD_REACH_PX` (it plus 2 px).

## Reference games

- **Shattered Pixel Dungeon** (`Level.adjacent`, `Hero.actInteract`), **Brogue CE** (`nbDirs` in `Movement.c`: eight directions) and **DCSS** (`adjacent` in `coord.h`): beside means the eight cells around, corners included. Borrowed: the same rule, said in distance because our bodies are not on a grid.
- **Don't Starve Together** (wiki: *Controls*): the action key looks for the nearest thing over a wide radius and walks the character to it. Rejected: walking by itself fights the player's own movement near the shore and the patrol; only the generous reach is taken.

## Decisions

- **D1, 1.5 tiles (24 px).** Two corner cells are 22.6 px apart, so 24 px takes in all eight with a pixel to spare, and a thing two cells away (32 px) stays out. Two things a cell apart may now both be in reach; the nearest still wins, so what the player stands on or faces is what the prompt names.
- **D2, one number.** No second reach for palms or rafts: a rule a player learns once.
- **D3, the iguana follows.** Its design is that a hand arrives first only from behind at noon. Behind it now notices at 1.59 tiles by day and 0.79 at noon, on both sides of the new reach as before.
- **Solo.** The same rule with exactly 1 player offline; the test plays it alone.
