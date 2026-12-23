## What was wrong

`RouteSighting.gone` is known on every peer and hides the carrier, but `IslandRoutes._sees_starter` only asked whether the route's hour and weather show it, not whether it is there. `reveal_all` and `reveal_hidden` did not ask either, nor did the libreta (`WayOut`). Found in a drawn run: the notice of the loss, and three pictures later the invitation to tie the boat down.

## Reference games

- **Shattered Pixel Dungeon** (`journal/Notes.java`, `Notes.remove`): a landmark leaves the journal when it is used up or its owner goes. Borrowed as it is.
- **Brogue CE** (`Items.c`): a thing that was detected and is gone loses its mark (`ITEM_DETECTED` is cleared and the cell drawn again). Borrowed: what the player is told about follows what is there.
- **DCSS** (`dgn-overview.cc`, `unnotice_feature`): a portal that closes is struck off the overview. Borrowed as it is.
- **Don't Starve Together** (wiki, "Map"): an icon stays on the map until somebody goes back and sees that the thing is gone. Rejected here: the notice row has just said that the boat was taken, so the character knows.

## Decisions

1. **One question, `has_gone`**, asked by whoever finds, names or lists a way, so the next of them has it at hand.
2. **Struck off, not crossed out.** The libreta answers "how do I get out of here", so it lists what still works. The day's page about the storm is written elsewhere.
3. **A piece of map is not spent on it.** `reveal_from_keepsakes` leaves lost ways out of what it can show, so the keepsake waits for a way that serves.

## Solo

Both tests are of one offline player on the storm key.
