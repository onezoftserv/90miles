## What was wrong

`IslandRoutes` keeps two lists: `discovered`, which the host's rules read, and `told`, which the libreta reads (`WayOut`). A route found on foot, or shown by the lady of the cayo or by the piece of map, goes into both. `reveal_all`, which Tomás and the lookout use, wrote only the first, because each of them shows the hints in its own words and a second notice was not wanted. Found by comparing what the host and a friend know of the same island after using everything on it.

## Reference games

- **Shattered Pixel Dungeon** (`journal/Notes.java`, `Notes.add`): a landmark goes in the journal however it was seen, by walking or by a scroll of magic mapping. Borrowed: how a way was learnt makes no difference to the notebook.
- **Brogue CE** (`Items.c`, `MAGIC_MAPPED`): what magic mapping shows stays on the map, only drawn in another shade until it is walked. Borrowed the staying; there is no second shade here.
- **DCSS** (`dgn-overview.cc`, `seen_notable_thing`): the overview lists every altar and shop seen, from any distance. Borrowed the same way.
- **Don't Starve Together** (wiki, "Map"): what a map scroll reveals is on the reader's map from then on. Each player has their own; here the libretas share it, as they share a way found on foot.

## Decisions

1. **At the source.** `reveal_all` writes the libreta's list itself, so the next one who names every way off cannot forget it.
2. **No second notice.** Clients hear it with `receive_told`, which writes and says nothing, and not with `receive_found`, which shows the hint.

## Solo

The test with one offline player climbs the lighthouse and reads the libreta before and after.
