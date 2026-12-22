# Design: los-pies-de-el-loco

## Decisions

**D1. The person moves, not the battery.** The find is worked out by every peer from the layout with nothing sent, its place is in the spec and rides with other rolls. The person is the host's to place, after the island is built.

**D2. Two tiles, not one.** The interact button reaches a tile and a half and goes to the nearest. Two tiles apart, each has ground where it is the only one in reach.

**D3. All the heavy finds, everywhere.** A reef's rolled drum could land under Ramón's or a camp's feet in the same way. `laid_cells` gives the rolled one and the POIs' own as `furnish` lays them; what rode with the raft lies by its site, where nobody stands.

**D4. No priority for talk.** Putting people above things would hide whatever lies beside them, which is this bug the other way round.

## Reference games

- **Brogue CE** (`Architect.c`, `restoreItems`; `getQualifyingLocNear` with `HAS_MONSTER | HAS_ITEM`): an item is set down on a cell with nobody and nothing on it. Borrowed: the same rule, asked by the one placed last.
- **Shattered Pixel Dungeon** (`Hero.handle`): on a cell with a character and a heap the character wins, always. Rejected: it works when a click names a cell; a button that reaches round the player has to choose by distance.
- **DCSS** (`mon-place.cc`, `monster_habitable_grid`): where somebody may stand is asked once, at placement. Borrowed.
- **Don't Starve Together** (wiki, *Controls*): the action button takes the nearest thing, and the mouse names one. Borrowed: the nearest; there is no mouse picking here, so nothing may share a spot.

## Risks

- He may stand a cell further from the cave mouth. On the islands looked at (both faces, seeds 5 and 11, and the tours of 3 and 8) he stands two tiles from it, on another side than the battery.
