# Design

**Reference games.** Shattered Pixel Dungeon and Brogue CE both keep what they draw of a level between pictures and touch only the cells that changed (the tilemaps' `updateMap`, `refreshDungeonCell`, from memory, not read again for this change). Borrowed: draw what changed. Rejected: cell by cell bookkeeping, because our map changes only while the player walks, and nobody walks with the map open except the others. Don't Starve Together is closed; nothing taken.

**D1. A picture with a pixel for each cell.** The land's colours are flat, so drawing it larger with whole pixels gives the same squares as before, at any size. The colour of a cell is the ink laid over the paper, worked out once.

**D2. The coast stays lines.** It is one pixel of the page wide at any size, so it can not be in that picture. Its pieces are kept as cells and sides, 400 to 530 on the largest islands, and drawn as they were.

**D3. When it is made again.** When the island, the cells seen or the cells charted are not those of the last time. The three are what the page already watched.

**Not here.** Painting only the new cells: making it whole takes 6 to 26 ms on a fast machine, when the page opens.
