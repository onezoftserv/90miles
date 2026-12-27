# Design

**Reference games.** Shattered Pixel Dungeon was made for a phone: two fingers bring the level nearer round what is between them, one drags it, and a finger has to move a little before it counts as dragging (`CellSelector`, from memory, not read again for this change). Borrowed: all three. Rejected: its zoom button that goes back to one size, because "-" always ends at the whole island. Brogue CE names what is under the pointer beside the map; borrowed as the list that lights up. DCSS lists the kinds of things on a level and goes to the next of each with a key (`viewmap.cc`, also from memory); borrowed: a name in the list brings the nearest into sight. Don't Starve Together's map zooms with two buttons and moves with the stick (wiki page "Map"); its icons keep their size at any zoom, as our marks do.

**D1. The page draws, this only sizes and moves.** `MapPage` already finds the largest whole number of pixels a cell can take in its chart's room. So on a phone the chart is made as large as the island is at the pixels wanted, inside a box that cuts it, and the page draws it as it always does. No code of the page changes; it has its own copy of the tuning, with the larger marks and up to 12 pixels a cell.

**D2. Whole pixels.** A cell takes a whole number of pixels at any time, also between two fingers, so its squares are even. A drawing takes under a millisecond (`el-mapa-de-un-trazo`).

**D3. It opens on what is known.** Just landed, that is a disc of 20 cells on an island of 112: at the size of the whole island it would be 3 mm. With the charts it is the whole island.

**D4. A tap on a mark lights a name.** One idea instead of two: the list says what the rings are, and the rings where the list's things are. Nothing pops up over the chart, which a finger already covers.

A bench or a sign that would cover another mark is drawn a little beside its place (`MapPage.chart_marks`), and the ring and the finger go by where it is drawn.

**D5. Every finger on the chart is the chart's.** `PhoneFrame` offers a finger to the chart before it makes a mouse of it, because a mouse has no second finger. A finger that lands elsewhere is what it always was.

**Not here.** A button for the map on the glass in play: the menu is one tap away, and the glass has no room to spare. The libreta, which is next.
