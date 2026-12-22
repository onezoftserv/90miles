# Design: la-ficha-en-grande

## Reference games

- **Shattered Pixel Dungeon** (`WndSettings.java`: `SPDSettings.interfaceSize`; `WndInfoItem.java`, `resize`): the interface has sizes of its own, and an item's window is as tall as its words. Borrowed: the window follows the text. Rejected: rebuilding the scene when the size changes; ours is read again each time a window opens.
- **DCSS** (`initfile.cc`: `tile_font_crt_size`, `tile_font_msg_size`, `tile_font_stat_size`, `tile_font_tip_size`): every region has its own font size, the item tips included. Borrowed: item texts count as reading text. Rejected: one number per region; one choice covers them all.
- **Brogue CE** (`Rogue.h`: `printTextBox`): an item's text opens in a box that finds its own height. The same idea as above.
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): nothing there on text size, so nothing is claimed or taken.

## Decisions

**D1. The same font, rows 15 px apart.** `comodidad` puts rows 16 px apart. A card may hold 16 rows and a list 13, and at 16 px the tallest would reach the clock. The letters are the same; only the air between rows is a pixel less.

**D2. Everything ends over the notice row and grows up.** The windows keep their place at the foot of the screen, where the eye goes for them. With large letters the item line needs 6 px more, so the notice row rises 8 px and the windows end at y 290.

**D3. Same rows, same words.** Rows are still cut and wrapped by glyphs, as the content checks count them, and the window is wide enough for the widest real row. A test measures every item, recipe and set piece in both languages, so a new one that does not fit fails there.

**D4. What the player opened reads over the libreta's card.** At this size the two can meet. The libreta keeps its entry; the card and the list are there because somebody asked for them.

**D5. What stays small.** The meters, the clock, the journey row, the objective, the weight and the digits on the slots: glances, with bars and marks beside them, packed to the pixel. The sky panel too: its rows sit under the drawing it explains.
