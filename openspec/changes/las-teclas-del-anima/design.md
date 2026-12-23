## Reference games

- **Shattered Pixel Dungeon** (`WndKeyBindings.java`, `ui/ActionIndicator.java`), **Brogue CE** (`Buttons.c`, the hot key's own text colour) and **DCSS** (`tilereg-cmd.cc`): a key that can be pressed is marked off from the word that says what it does, and words over the map stand on a dark box. Borrowed, as the rest of our HUD already does it.
- **Don't Starve Together** (the wiki's "Ghost" and "Controls"): a ghost's only action, to haunt, is offered with the same key picture as any living player's. Borrowed: the dead read the same hand.

## Decisions

1. **The bag line's plate**, as `SuertesRow` already wears it: a dead player's bag line is hidden, so its place and its look are free. No new style.
2. **Key caps by the font**: it draws `[E]` as a key. The keys go in brackets in the text data, where every other line has them; no code draws a key.
3. **As wide as the words**, on whole pixels, in the middle of the watching line; and world marks keep off them, as off any piece of the HUD.

## Solo

Nothing to draw: alone nobody is an ánima. Tested.
