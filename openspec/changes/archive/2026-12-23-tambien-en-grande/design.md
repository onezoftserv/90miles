# Design: tambien-en-grande

## Reference games

- **Shattered Pixel Dungeon** (`SPDSettings.java`: `KEY_SCALE`; `ui/GameLog.java`): one scale covers the log of what happens and the windows alike, so no sentence is left behind. Borrowed: the size belongs to every sentence, not to a list of windows. Rejected: scaling the meters and the buttons with it.
- **DCSS** (`options_guide.txt`: `tile_font_msg_size`): the message area, where a danger is told first, has its own size. Borrowed: messages about dangers are reading text. Rejected: one number per region.
- **Brogue CE** (`IO.c`): messages and map share one grid of letters that grows with the window. Nothing to take: our picture is always 640 by 360.
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): nothing there on text size, so nothing is claimed or taken.

## Decisions

1. **The same letters as everywhere else** (`Letra`): 16 px, rows 16 px apart.
2. **The crossing's line gets a wider row, 360 px, and up to three rows.** Its letters are half as wide again, so 320 px and two rows would cut lines. 360 px about the middle stays clear of the meters and of the raft's window; three rows end over the vessel, which rides in the middle of the view.
3. **A call may be 240 px wide** in place of 160, the same words to a row, so it keeps to four rows at the most, and the coast guard's own to three.
4. **The line between islands may be 600 px wide** in place of 400. Nothing else is on that screen.
5. **Read when the words are shown.** The crossing's line follows the setting at once, as it is drawn every frame; a call or a libreta's line already on show keeps its size for the seconds it has left.
6. **What stays small stays so**: the objective, the numbers that float up and the weather's name are glances, as `comodidad` D5 and `la-ficha-en-grande` D5 say.

## Solo

The same with 1 player, offline; every test here runs with one.
