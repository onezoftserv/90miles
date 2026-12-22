# Design: cada-uno-en-su-lao

## Decisions

**D1. Twelve tiles.** The picture shows nineteen tiles to a side and eleven up and down. Twelve puts the second camp out of the first one's talk and its pile, and still in the picture across, so it is found from the first.

**D2. Stood last.** The people are stood in the order of their names, and a camp called "los del motor" came before Ramón. Whoever keeps apart is stood after those who do not, so it is the camp that moves over and never Fefa's house.

**D3. Near is better than nowhere.** An island with no sand that far from everybody stands the camp at the nearest cell, as before. A camp is a trade and a story, and the sandbars are small.

**D4. Yoyo on the fourth.** He needs a crossing after his island, three light parts on the ground and a motor. The fourth reef gives all three and has Mirta alone. The fifth keeps Tito, Fefa and Eusebio. A run whose fourth island is no reef misses him, as it missed him when the fifth was none; the two are offered the reef as often.

**D5. One raft with nobody.** The piece keeps its aura, its rite and its odds. On an island that holds the empty raft it is that raft: nothing more is drawn, and what is read is the raft's own text. The marked raft tells that its people were taken aboard, so it is left out of it.

**D6. The weight falls on the way to the planks.** The empty raft is worth walking to on every reef, so on about one reef in eight the best wood costs a little Ánimo, and the rite there pays it back. That is a choice, and the wreck on empty sand was none.

## Reference games

- **DCSS** (`maps.cc`, `_map_safe_vault_place`): a vault is only laid where it clears what already stands. Borrowed: whoever comes later is the one that keeps clear.
- **Brogue CE** (`Architect.c`, `buildAMachine`, `MF_FAR_FROM_ORIGIN`): a feature of a machine says it goes far from the origin. Borrowed: "far from" as data on the thing. Ours has a fallback, since a camp that fits nowhere is worse than a near one.
- **Shattered Pixel Dungeon** (`actors/mobs/npcs/`, one quest giver a region: `Ghost.Quest`, `Wandmaker.Quest`, `Blacksmith.Quest`, `Imp.Quest`): the people are spread over the floors. Borrowed for Yoyo.
- **Don't Starve Together** (wiki, *Pig King*, *Touch Stone*): one place of a kind in its biome, with clear ground round it.

## Risks

- On the smallest islands a camp may now stand by the landing, twelve tiles from the hut's people. It is met first, and it says hello first.
