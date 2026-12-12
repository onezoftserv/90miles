# Design: el-pop

## References

- **Shattered Pixel Dungeon** `ui/Toolbar.java` (`PickedUpItem.update`, `pickup`): a picked-up item's sprite flies from its tile to the toolbar's backpack button over 0.5 s, shrinking with the square root of the time left. Borrowed: the HUD answers a pick-up with motion at the destination. Already covered by el-recogido for the world half (to the hands), so here only the slot answers.
- **Don't Starve Together** (the owner's ask; no wiki page documents inventory animation, so this is [unverified] and from the game as played): slots react when an item enters them. Borrowed: the slot's reaction. Changed: a hop instead of a scale pulse, for native-resolution pixel art.
- **Brogue CE** and **DCSS**: the message log says "you now have 3 coconuts"; nothing moves. Rejected for us: the notice row is for refusals and the selected item's line.

## Decisions

- D1. A gain is read from what the slot showed last (item id and count), in `StripSlot.show_item`, so every path that fills a slot (take, craft, hand-over, catch, load) is covered with no new signal.
- D2. The slot processes only while it hops.
- D3. `InventoryStrip.bind` makes every slot forget what it showed, so a new body or a spectated teammate does not hop its whole strip.
