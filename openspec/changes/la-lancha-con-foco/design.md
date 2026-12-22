## Context

`AlbumKeeper` says each kind's sight line once ever on a machine, within `SIGHT_TILES` (7). That suits a crab. The view is 40 by 22.5 tiles, and the boat keeps to deep water.

## Reference games

- Brogue CE: `updateFieldOfViewDisplay` in `Movement.c` says "you see" for a thing the moment its cell comes into the field of view, however far. Borrowed: what is in view is what is met.
- DCSS: `_check_monster_alert` in `player-notices.cc` announces a monster that comes into view, and never one that does not. Borrowed the same.
- Shattered Pixel Dungeon: `Hero.checkVisibleMobs` interrupts for mobs in the field of view. Borrowed: sight, not nearness.
- Don't Starve Together (wiki page "Character quotes"): a character says a line about a thing when told to examine it, and some things have another line by state. Borrowed: a second line for a second state.

## Decisions

- **D1. A flag on the kind, not a longer reach for all.** Naming every crab at 18 tiles would empty the album in a minute. Only the patrol boat sets it now.
- **D2. "Well inside the view" is 18 by 9 tiles each way,** two short of the edges, so the line never speaks of something that is not on the screen.
- **D3. The night line replaces the day line that once.** Said one after the other they would be a lecture. The album's row keeps the day line, so the page teaches the other half.
- **D4. A roof and the fire, no crouching.** Both are true at night: the hint in the album says the same, and the prompt to put a fire out exists.
