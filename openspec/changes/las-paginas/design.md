## Context

`libreta-page` and `el-mapa` made both pages as one panel, 568x310 at (36,12), with "Volver" under it. Their tests pin the route's scale, that each label fits its column, that the chart fits and what the map knows. The page's place and the track's own scale stay.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndJournal.java` keeps guide, alchemy, notes and catalog in tabs (`WndTabbed`), and its `NotesTab` and `CatalogTab` give each record a picture (`rec.icon()`). Borrowed: a picture for each kind of place. Rejected: tabs. Our page is read from the top, where what is left to do stands, and up and down already scroll it with every device; the headings are what one looks for on the way.
- **Brogue CE**: `IO.c` (`printDiscoveriesScreen`, `printDiscoveries`) sets each kind of thing under a heading of its own colour. Borrowed for the sections. Its `displayMessageArchive` shows older messages paler: the route already does that with what is ahead.
- **DCSS**: `dgn-overview.cc` (`overview_description_string`) lists branches, altars, shops, portals and notes under headings. Our page's order is the same idea. `viewmap.cc` (`_draw_title`, `_draw_level_map`) draws the level with the tiles of its features and a title over it. Borrowed: a landmark on the map looks like the thing.
- **Don't Starve Together** (wiki pages "Map" and "Category:Map Icons"): the map is a drawn sheet, unknown ground is blank, and each structure has a little picture of its own. Borrowed: all three. Rejected: its torn, dark edges, since our chart is one the player unfolds.

## Decisions

1. **The paper is a picture behind the page**, and the page a clear panel over it (`PaperOver`). The page keeps its place, so whatever measures it still does.
2. **Two pages as wide as each other**, or it is no notebook: the writing goes from 291 to 244 px and wraps a little sooner; it scrolls anyway.
3. **Drawn by a script** (`tools/art/libreta.py`), as the rest of the kit, in the master palette.
4. **The raft marks the party ashore and at sea**: one thing to look for. Its red also marks the stop's miles, in a darker red than the HUD's, which would be lost on the sea.
5. **Pins stand on their tip.** A picture of 7x8 centred on a cell of 3 px would hide the ground it speaks of.
6. **A picture instead of an ink and a size** in `map_tuning.tres`: a new landmark brings its picture, and a test finds two that look alike.
7. **The coast is drawn cell by cell**, a pixel on each side of the land that touches water the map knows. Unknown ground has no line, so the edge of what was seen is not taken for a shore.
8. **Water in two light blues.** The deep's old ink was the game's dark sea, heavier than the land it goes round.
9. **The scroll bar gets its width in the theme**, 6 px, so every list has it; its track is brown, which reads on paper and on the dark windows.
10. **Large text only on the left page.** The route has a fixed scale and names that would not fit.

## Risks

- The scroll bar takes 6 px from the words beside it on the pages that scroll (libreta, credits, keys, summary). Their tests measure the words.
- Another thread writes the end-of-run summary: only the bar changes there.
