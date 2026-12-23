## Context

`lo-justo` made the rule (`Letra.label_px`: the narrowest width at which a text takes the same rows). The ending's caption was not on its list.

## Reference games

The reading is `lo-justo`'s own (its design.md), nothing new was opened: **Shattered Pixel Dungeon** (`windows/WndMessage.java`) and **Brogue CE** (`IO.c`, `printTextBox`) let the words decide the width; **DCSS** (`tilesdl.cc`, `render_tooltip`) too; **Don't Starve Together** has no box to break rows in. Borrowed here: the same, for the rows and not for the frame.

## Decisions

1. **The caption keeps its width.** It holds a heading and two lines that change as they are read; a frame that breathed with each would draw the eye off the picture. Only the rows inside are narrower.
2. **A line that fits its last row to the pixel may take one row more.** `label_px` counts a space after every row, the last one too. It happens to fewer than one line in twenty, and the caption has room for it.

## Risks

- None known: the longest caption still keeps to the lower half, with the large letters too (`test_las_estampas_card`).
