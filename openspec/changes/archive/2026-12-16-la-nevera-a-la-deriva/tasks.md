## 1. Data

- [x] 1.1 `cerveza.tres`: "Lata de cerveza", category WATER with no `water` tag (as the rum), stack 4, weight 0.4, no spawn weight, no trade value; a DRINK use of 1.5 s with thirst +5, thirst −5 after 60 s and +10 Ánimo to the players within 3 tiles; its words with no brand.
- [x] 1.2 `set_pieces/floating_cooler.tres`:
  - its words and name;
  - bands MID and FAR, `chance` 0.2, `once_per_run`;
  - OFFSHORE at 6 tiles;
  - `spawns`: reef shark ×2;
  - `contents`: canned_food ×2, pescado_salao ×2, compota ×1, cerveza ×1;
  - one choice `agarrar` with its words and its refusal (the no-room line).
- [x] 1.3 HUD text: the prompt `grab_cooler` ("Agarrar" + "la nevera") and the line `nevera_deriva_seen`, in Spanish and English. The no-room line is the choice's own refusal (`refusal_es`/`refusal_en`).

## 2. The sharks' own range

- [x] 2.1 `Creature.home_range_tiles` and `Creature.prowl_range()` (its own range above 0, else its data's `prowl_tiles`).
- [x] 2.2 `PatrolCircleStrike` reads `prowl_range()` wherever it read the data's `prowl_tiles`. The reef shark's data stays untouched.

## 3. The keeper

- [x] 3.1 `NeveraDeriva` (`scripts/world/nevera_deriva.gd`), every peer:
  - `furnish(session, built, index, chain, spawner)`: it stands where the piece fits, rolls and is not taken, never off-graph;
  - the cell on its own dice (6 tiles, then 7, 5 and 8, from the built terrain);
  - a session child named `NeveraDeriva`.
- [x] 3.2 Host:
  - the two sharks from the piece's `spawns`, through the spawner, on deep cells within 3 tiles on the piece's own dice, each posted at the cooler with a range of 4;
  - none without a spawner.
- [x] 3.3 The grab point:
  - an `Interactable` (1 s, `grab_cooler`), offered to a swimming player who can act within 1.5 tiles while it floats;
  - the host builds the bundle from `contents` and calls `add_bundle(&"nevera_cerrada", …)`;
  - taken: the run flag `set_piece:floating_cooler:agarrar`;
  - refused: the line to the holder (`receive_refused` for a client).
- [x] 3.4 Every peer:
  - reads its run record for the flag every step and takes the cooler off the water once it is set;
  - the first-sight line once a stay for its own player on the island within 10 tiles.
- [x] 3.5 `NeveraDerivaView`: the closed cooler's icon bobbing 1 px on a 1.6 s loop with a foam ring, no shadow, under swimmers; gone when taken.
- [x] 3.6 `SandbarIsland` furnishes it right after `_place_creatures()` (passing the spawner, or null), so its sharks spawn after the island's own.

## 4. Art

- [x] 4.1 The can's 16×16 icon, hand-drawn in `tools/art/fixes/items/cerveza.png` in the master palette (pull tab, coloured band, no lettering).
- [x] 4.2 Build the icon into `game/assets/art/items/` with its licence blocks in both `License.txt`, add it to `tools/art/item_icons.json` and re-pin the icon count (138 → 139).

## 5. Tests

- [x] 5.1 `test_la_nevera_a_la_deriva.gd`:
  - the piece's and the beer's data;
  - the roll's rate over 2,000 seeds, never at seed 0;
  - only the mid and far bands;
  - the cell on 30 seeds of each mid and far chain (deep, 5 to 8 from land and 6 on at least 95%, the same twice, one on every island);
  - nothing else moves (pinned on and off);
  - the sharks: two, within 3 tiles, with their post and range, and their goals within 4 tiles;
  - the grab offered only to a swimmer within reach;
  - the bundle and its contents;
  - no room;
  - the flag, and gone for the run;
  - the beer's effects, solo and near.
- [x] 5.2 `test_la_nevera_a_la_deriva_solo.gd` (1 player, offline, through the shell): the piece pinned on island 3; the first-sight line; the lone player swims out and takes it; the closed cooler with its contents in the strip; opened ashore; the beer drunk alone; the sharks round it.
- [x] 5.3 `test_la_nevera_a_la_deriva_net.gd` (host and client): the same cell on both; a client's grab gives the client the cooler, and it is gone on both; a joiner after the grab finds none.
- [x] 5.4 Run the touched and neighbouring tests:
  - the reef shark, the bull shark, the drone, the contest, the cooler, the sala, creature spawns and the item and art counts;
  - then import twice, smoke and the full GUT suite in its 3 shards;
  - the four Python tool suites.

## 6. Docs and bands

- [x] 6.1 `docs/ISLANDS.md`: the set piece's row and the §"Set pieces" bullet say it is built by `la-nevera-a-la-deriva`. `docs/ITEMS.md`: the beer. `TASKS.md`: the entry under the islands' follow-ups.
- [x] 6.2 Bands on the shipped journey, main against this change, careful 1–20 and four players 1–10, paired. The table goes in design D11.
