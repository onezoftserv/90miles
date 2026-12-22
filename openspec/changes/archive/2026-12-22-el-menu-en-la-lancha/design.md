# Design: el-menu-en-la-lancha

## Decisions

**D1. Dry ground first, roots when it is far.** Three tiles is what "beside" means for every page that is right today. Rejected: roots for every page (some would move for nothing) and a flag on the page (the next page of a sunk place would need remembering).

**D2. The rule people already have.** El Chino stands in the roots by `NpcPlacement.HIDING`; a page asks the same function for the same ground.

## Reference games

- **Shattered Pixel Dungeon** (`SpecialRoom.paint`, `Level.drop`): a room's document is dropped inside the room. Borrowed: the place owns the page.
- **Brogue CE** (`Architect.c`, `restoreItems`, `getQualifyingLocNear`): an item goes to the nearest cell that can hold it, and what can hold it is asked of the ground. Borrowed.
- **DCSS** (vault `.des` files, `ITEM:`): a vault's items are placed on its own glyphs. Borrowed: never across the level.
- **Don't Starve Together** (wiki, *Set pieces*): what a set piece holds is scattered within it. Borrowed.

## Risks

- One more pick-up by the boat, where three people stand. It keeps a cell away from each of them.
