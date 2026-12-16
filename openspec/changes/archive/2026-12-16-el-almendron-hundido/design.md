# Design: el-almendron-hundido

## Shape

`IslandRoutes.closed_by_run` is static and pure (a `RunRecord`, a chain id, rows), so tests read it without a level. It reads only FLAG_SET conditions: a run flag can be read once for the whole island, while every other kind (an item in hand, a background) needs a player and belongs to the start.

## Decisions

1. **Shut at offer time, not at the roll.** Rolling the gate into the generator would make island texts and hashes depend on run flags. The roll stays as it was; the car's row may still be rolled and simply is not offered.
2. **Every row of the chain is read.** The resort's row lives on a variant of `storm_family`, so the chain's variants' rows are read too; a route shut on any row of the island's chain is shut.

## Reference games

`reference/` is not cloned in this checkout. No code, data, number or text is copied from any game.

- **Don't Starve Together** (wiki "Boat"): a boat that sinks is gone with what it held; a new one has to be built. Borrowed: what is lost at sea stays lost.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: from memory, unverified: run state that closes later content (a destroyed altar stays destroyed). Borrowed in spirit only.
