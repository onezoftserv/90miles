## Decisions

1. **A POI may say that it is drawn** (`PoiData.drawn`). A look used to come only with a workbench, a use or a hull, so a POI that is only a place had none. The island's text already carries the cells of those that have one; it now carries these too, and nothing else about them.
2. **The mark is drawing, picked from the cell** (`PoiLooks`), not a second POI. A second POI would need its own row in the reef's tables and would move every island after it. The cell is in the island's text, so every peer and every reload draws the same raft without a word on the network.
3. **Flat, under everything.** Its finds lie on and round it, and a player can stand on it. No collision, so no path changes.
4. **The tube and the jug roll last, on dice of their own** (`laid_last`, `own_dice`), as the fallen shack's rows do: no other find moves.
5. **No Ánimo lost at an unmarked raft.** The list asked for −5. The set piece `balsa_rota` already does that with a raft, and this one is on every reef, so the sum would be a toll on the journey and not a moment. The two looks tell it without a number. Rejected for good, not put off.
6. **No lettering on the mark.** A cross reads at this size and names no service.

## Reference games

- **Shattered Pixel Dungeon** (`Bones.java`): a dead hero's gear waits in a later run. Borrowed: somebody else's trip told by what is left of it. Rejected: that it is the player's own last run; these are strangers.
- **Don't Starve Together** (wiki: Set Piece/DST): the failed survivor's skeleton lies with its gear and is never a trap. Borrowed whole: the raft is never a trap, and what lies by it is what that trip would have carried.
- **Brogue CE** (the "Remnant" area in `variants/GlobalsBrogue.c`, carpet ringed by ash with a few statues): a place whose look alone says that something ended there. Borrowed: the drawing tells it, with no text and no rule.
- **DCSS**: its vaults are placed whole, with their own monsters and loot. Not wanted here: the raft's ground stays the island's own.
