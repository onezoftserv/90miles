## Reference games

- **Shattered Pixel Dungeon** (`tiles/DungeonWallsTilemap.java`, `tiles/RaisedTerrainTilemap.java`) and **DCSS** (`tilepick.cc`): one thing a cell, so nobody stands under a big picture; a raised tile is drawn over the hero's row and leaves the head clear. Rejected: a boat here is six cells long and people walk under it.
- **Brogue CE** (`IO.c`, `getCellAppearance`): the creature always wins its cell. Borrowed: whoever is there is seen, whatever lies on the same spot.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`; the wiki's "Boat"): what stands in front of the player goes see-through when it would hide them. Borrowed before (`a-la-medida`); this closes the row between.

## Decisions

1. **The opening starts one pixel before the foot** (`NOTHING_UNDER` from 0 to -1). Moving the boat a pixel back would shift every boat's place in the water.
2. **Only what has nothing solid under it.** Beside a palm or a house on the same row a person stands clear of the trunk, so they keep their seven pixels.
3. **What lies on the row shows too**, all along the boat: the middle of a boat is no trunk.
4. **Never round its owners.** The smugglers stand on that row beside the bow; the boat is theirs and stays whole beside them.

## Solo

The test is the lone player on the smugglers' row.
