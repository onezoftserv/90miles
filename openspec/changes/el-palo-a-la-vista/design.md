# Design: el-palo-a-la-vista

## Decisions

**D1. The raft moves, not the mast.** The mast asks for three tiles of deck on every side, which on the smallest deck leaves the one middle cell. The rim has a dozen cells at the same walk from the landing, so there is always another.

**D2. The ground of the raft is one function.** Four tiles along the row of its site and the one behind it, from the site toward the land beside it, which is how the look offset draws it (`StructureArt.land_side`). The generator, the domino box and the tests ask the same function.

**D3. Only the buoy asks.** On the other islands the signature place is seconds away from the landing and no raft reaches it. Asking there would move the sites of islands that have nothing wrong.

**D4. Pick-ups stay as they are.** A stick beside the raft is drawn on top of it or at its edge and its prompt shows. Only what must be read is kept clear.

## What other games do

- **Brogue CE** (`Architect.c`, `addTileToMachineInteriorAndIterate`, the `occupied` grid): a machine marks every cell it uses and the next feature stays off them. Borrowed: the raft's drawn ground counts as used.
- **DCSS** (`maps.cc`, `_map_safe_vault_place`): a vault is laid only where its whole footprint is clear, not only its corner. Borrowed: the footprint, not the site's cell.
- **Shattered Pixel Dungeon** (`levels/RegularLevel.java`, `randomDropCell`): drops keep off the cells of the entrance and the traps. Borrowed for the box and its clue.
- **Don't Starve Together** (wiki, *Boats*): a boat moors at the shore's edge and never lies over land, so nothing is hidden. Rejected: our raft is built on the sand, by hand.

## Solo

The same with one player, offline, who has nobody to tell them what the board says. Tested on 200 buoys and on the box's island alone.
