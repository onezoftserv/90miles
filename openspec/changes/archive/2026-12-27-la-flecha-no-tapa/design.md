## Context

`CrossingHud` breaks a line into rows with `Letra`, which knows the size the player asked for. `DangerMark` puts its flag inside the window when the words leave room for it, else beyond the window's end. The words' width it was given came from `HudStyle.text_px`, which always measures small letters. The test of the flag ran with small letters only.

## Reference games

- **Brogue CE**: borrowed. Whatever is put beside a text is placed from the text's own drawn length (`IO.c`, `strLenWithoutEscapes` before every centred or framed message), never from a length kept elsewhere.
- **DCSS**: borrowed. A message is broken to the width that is left once the first column is taken for its mark (`message.cc`, `out_width`): the mark's place comes off the row first, then the words are broken.
- **Shattered Pixel Dungeon**: nothing to borrow. Its danger sign (`ui/DangerIndicator.java`) holds a number and no words.
- **Don't Starve Together** (wiki: Controls, settings): rejected. Its warnings are spoken lines over the head with no side marked.

## Decisions

1. **Measured where it is written.** `Letra.widest_px` of the rows on show, the same question the row itself asks.
2. **The flag's place comes off the row, on both sides.** The words stay centred over the raft, so the place is taken twice. Taking it once would push the words off the middle, where the eye already is.
3. **Only with large letters.** Small ones leave the room already, and breaking a short call in two for nothing would make it slower to read.
4. **The rows stay within the most a large line takes.** The longest calls were tried on both sides; the test holds them to it.
5. **Solo and with friends alike**: each screen draws it from what it holds, with the letters that player asked for.
