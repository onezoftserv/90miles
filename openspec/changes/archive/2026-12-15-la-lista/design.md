# Design: la-lista

## References

- **Don't Starve Together** (wiki "Crafting" page for the menu; the slide and the shake are [unverified] details from the game as played): the hovered recipe pops out of its column, and a refused action gets a "can't do that" reaction. Borrowed: the slide on the highlighted row, the shake on a refusal. Rejected: the recipe's picture next to the row (our rows are text).
- **Shattered Pixel Dungeon** `ui/RedButton.java` and `windows/WndBlacksmith.java` (buttons that dim when they can't be used, and a shake-free refusal by message): we already dim; the message stays.
- **DCSS** `menu.cc` (the highlighted line in a menu is shown in a different colour only) and **Brogue CE** `buttonInputLoop` (the hovered button lights): kept the colour, added the slide.

## Decisions

- D1. Offsets are whole pixels, so text never resamples at native resolution.
- D2. The shake is driven from `_process`, which already re-lays the rows each frame; `shake_step` is public so a test can step it at its own rate.
- D3. Closing the list stops the shake.
