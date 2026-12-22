## Context

`ItemCardText.build` makes the rows, `ItemCard` draws them. The card sits over the notice row, its bottom fixed at y 304.

## Reference games

- Shattered Pixel Dungeon (`WndInfoItem`, `ItemInfo`): the window is as tall as the item's text; nothing is cut. Borrowed: the text decides the height.
- Brogue CE (`itemDetails` in `Items.c`): one flowing paragraph with what it does and what it is. Rejected: our rows of numbers read faster in a real-time game.
- DCSS (`get_item_description` in `describe.cc`): the text scrolls. Rejected: the card is held open with one button while the world moves, so it must be read at a glance.
- Don't Starve Together (wiki "Examine"): one short spoken line. Our words are longer because they teach the use.

The clones in `reference/` are not in this session; the names come from earlier notes.

## Decisions

- **D1. The words yield to the numbers.** They take the rows left, up to `description_rows`. A full card drops words first, never a use.
- **D2. 16 rows.** Every item's card is whole at 16 in both languages; the tallest (168 px) still clears the meters, the clock and the notice row. Most cards stay under 12.
- **D3. Break at words.** A single word wider than a row is still cut.
- **D4. Solo uses.** A use on a teammate is left out only when the item has a use of the same kind for oneself (rain cup, coco). Aloe has one use for both.

## Risks

A tall card covers the middle of the screen while it is held. It closes when the button is let go, and the short cards of common items are unchanged.
