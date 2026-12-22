# Design

## Decisions

- **D1 On land the level says how you move, in the water it says who hears you.** No patrol hears a step on land, so tying its level to the patrol's rule could only make it silent. The warning stays where it is true: the stroke's level and the ripple. The loudest step (-3 dB) is under a stroke near a patrol (-2.25 dB), so the order the player learned still holds.
- **D2 The ground is read from the live terrain**, so a step on a flat the tide has bared or on a cut trail is right with nothing to keep in step.
- **D3 Two feet from one sample.** Every second step is 2.5 dB softer and 7% lower, on top of the bank's random pitch. At four steps a second a flat repeat reads as a machine; the alternation reads as walking. A second set of files was rejected: six more sounds for the same effect.
- **D4 Generated, as every other effect here** (`tools/audio/sfx.py`), in the mix's soft tier.
- **Rejected: teammates' steps.** With four players it would be sixteen steps a second, and the specification says each peer hears only their own.

## Reference games

- **Shattered Pixel Dungeon**, `Hero.move()`: after each step it plays WATER, STURDY (the `EMPTY_SP` floor, planks), GRASS, TRAMPLE (leaving high grass) or STEP, by the tile stood on, each with a small random pitch. Borrowed: one sound a kind of ground, picked from the map at the moment of the step, with a pitch spread. No sound, name or number of its was used.
- **Brogue CE** has no sound. **DCSS** plays only what a player's own sound pack maps to messages, and has no steps.
- **Don't Starve Together** (wiki page *Turfs*): every turf has its own step, and it is how a player knows a biome with their eyes on something else. Borrowed: the reason. We could not open the page from here, so this is from general knowledge of the game and not checked.

## Measured

Loudest 50 ms, bank level included, before and after, walking: sand -39 to -27 dBFS; rock, brush, mud, wet, planks and steel between -29 and -27. Running adds 3, crouching takes 6. The beds' own loudest 50 ms are -25.
