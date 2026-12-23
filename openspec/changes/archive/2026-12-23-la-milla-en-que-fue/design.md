## Reference games

- **Shattered Pixel Dungeon**: `Notes.java` files each record under the depth it was made at. Borrowed: a note belongs to where it was written.
- **Brogue CE** (`message` in `IO.c`) and **DCSS** (`note_occurred` / `take_note` in `notes.cc`): DCSS stamps each note with the place at that moment; the same idea. Brogue's messages carry no place.
- **Don't Starve Together**: no journal by place (`docs/REFERENCE_DST.md`); nothing taken.

## Decisions

1. **The HUD's own share of the crossing** (`journey_progress`): the libreta and the screen can't disagree, and a trip to an off-graph cay, which is no leg of the journey, keeps the island's mile as the HUD does.
2. **Only notes.** An island's line is written on arrival, at the island's mile, as before.

## Solo

The same with one player; the test is one offline player.
