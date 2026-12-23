## Context

The page has 576×328 pixels, 288 of them wide for what the focused row is. An ending's side already has its picture there (`EndingStamp`, 322×182). The islands are built at run time: the ones after the second by a generator, all of them dressed by the run's seed.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndJournal.java` (`CatalogTab`) and `ui/BadgesGrid.java` show a picture of a thing only as large as the thing is in the game. Borrowed: one pixel of the picture is one pixel of the world; a view is cut out, never shrunk.
- **Brogue CE**: `IO.c` (`displayFeatsScreen`) is a list of words; nothing to take.
- **DCSS**: `hiscores.cc` (`UIHiscoresMenu`) tells the focused row in full above its list. The page does so already; this gives it a picture.
- **Don't Starve Together** (wiki page "Scrapbook"): an entry's picture is large beside its facts, and one not found yet keeps its place in the book. Borrowed: the place that waits.

## Decisions

1. **Taken in the game, not painted.** A painter would draw eighteen views of places that already exist, and each would go stale alone when the ground or a house changes. `capture_postales.gd` plays the real shell, lands it on each cay with a fixed seed, takes the player, their words and their marks out of the picture and cuts 282×126 pixels around a cell chosen by eye. A few minutes take them all again.
2. **In the master palette.** Soft shadows mix colours the palette does not have; each goes to the nearest one as the eye tells them apart, hue before light, so a shadow on the sand stays sand. That is also why all are taken at noon: evening and night tints have no near colours.
3. **Not the live island in a small window.** It would be always true, but landing on a generated island takes seconds and most of the game's nodes, for a page that opens from the title.
4. **A resource of its own.** `VitrinaArt` is loaded with the title. The postcards (2.5 MB unpacked) load when "Lo visto" is first filled, and go with the page.
5. **A cay still to see shows nothing but its place**, as an ending not read yet does: its row's dark shape already says what kind of cay it is.
6. **A way off keeps its little scene**, three times the size: what it shows is a boat or an animal at sea, not a place to stand on, and the crossing is another scene of the game each time.

## Risks

- A postcard shows what the seed laid there that day (a bus stop, a fisherman): another run's cay is dressed otherwise. It is a postcard, not a map, and the words beside it tell what is always there.
- When the art changes and nobody runs the command, the postcards are of last season. `docs/ASSETS.md` says when to.
