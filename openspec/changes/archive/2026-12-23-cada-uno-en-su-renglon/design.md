## Reference games

- **Shattered Pixel Dungeon** (`effects/FloatingText.java`, `push`): texts of one place are kept in a stack by a key, and a new one pushes the others up. Ours does that for one body already; borrowed here for two bodies, but by where the texts are drawn, because our people stand between tiles.
- **Brogue CE** (`Rogue.h`, `MESSAGE_LINES`) and **DCSS** (`message.cc`): every change is a row of the message log. Rejected again: with four players the row would have to name who.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): no numbers float at all. Kept as ours (damage-feedback design D9).

## Decisions

1. **The whole column moves**, so the lines over one head stay together and in their order.
2. **By the rows as they are drawn, each frame.** Two floats that began at different times rise at different heights; a fixed push at the start would not keep them apart.
3. **The first of the session keeps the place over the head**, on every screen the same, so two friends talking about it see the same picture.

## Solo

With 1 player there is nobody beside them: the floats stand where they stood. A test says so.
