## Context

`TideBand.cave_cells` calls every shaded cell on rock a cave. It was written for the reef, whose cave is the only shade over rock there. `la-proa-no-es-cueva` took the freighter's bow out of it and `una-vez-por-viaje` the car run aground and the parajes; the buildings of the drawn islands stayed in.

## Reference games

- **DCSS**: borrowed. A tree of the swamp behaves as any tree, and is still a feature with a name of its own (`DNGN_MANGROVE`, `feature-data.h`), so no message about it says another tree's.
- **Brogue CE**: borrowed in part. Its machines ("areas" built from `blueprintCatalog`, `Globals.c`) carry their own flavour text with them, wherever they are dug. Here the find is the same everywhere and only what stands beside it changes, so two sets are enough.
- **Shattered Pixel Dungeon**: borrowed in part. `Level.tileName` and `tileDesc` are overridden by each region (the sewers' water, the caves' water): the same tile, told by where it is.
- **Don't Starve Together** (wiki: Quotes): borrowed. What a character says of a thing they look at names that thing, and never another that shares its code.

## Decisions

1. **Keep the find, change the words.** Taking the chamber off the coast cay would take two finds from every second island, and that is a number of the difficulty. Seen on screen it is a wet hollow in the rock with a staff beside it, and that is a good thing to come across by a village.
2. **What a cave is stands in one place.** `ShelterArtData.caves` already named the chains whose shade over rock is a cave, for the picture. El Loco's key joins it (its cave is drawn by its own place, so no picture is added), and the tide's keeper reads it as the island is furnished.
3. **Words for every hour and either tongue**, plain ones: the cave's jokes (the back of the guagua, open to the public) stay the cave's.
4. **"The water's coming in" and "The tide caught me inside!" stay for both**: they are true of whoever stands in the hollow.

## Risks

- None of the island is touched: the same seeds make the same islands.
