# Design: la-jaba-dice-que-no

## Reference games

- **Shattered Pixel Dungeon** is the one of the three made for phones: its quickslots are buttons of the glass, and the same button both shows the item and answers the finger, so what it says is said where the finger is (`ui/QuickSlotButton.java`, `ui/ItemSlot.java`). That is the idea kept here: the slot under the finger is the one that answers.
- **Brogue CE** and **DCSS** answer a refused item with a line of text, which this game has as well. Nothing to borrow.
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): no page we read says what becomes of a mark at the screen's edge when a window stands there. Nothing borrowed.

## Decisions

**D1. The glass reads the motion, it does not make one.** `HudPop` runs on the strip's own icon even while the strip is not drawn. The bag asks where that icon stands and draws its own there, so both always say the same, and a motion added later is on the glass with no more work. The last of an item is not drawn going out: the slot is empty by then, and keeping its picture for a tenth of a second was not worth a copy.

**D2. The arrow steps aside, and its frame stays as it is.** Lifting the whole frame over the written words would have moved every arrow to the south forty pixels up, also with nothing written. Friends' arrows already step along the edge, 11 pixels at a time; the raft's now does too, twelve steps at most, which clears two rows of large letters on every screen tried, for either hand. With no glass it hides as before. Over a roof (`techo-que-tape`) it means the one thing under it, so there it still hides and never steps aside.

**D3. Warnings are trimmed first, among themselves.** Trimmed by size first, what had just been heard went, and then a warning as well.

**D4. The arrows follow the list, not the talk.** They are shown while a window with rows is open, and not hidden while a talk is: a finger still down when a list closes would otherwise see them come and go. When a talk ends in a question the arrows come in with it, which also says that there is something to choose.

**D5. What is left out of a tall prompt is no warning.** Eight rows of 16 pixels do not fit between the goal's row and the hat, and pushed down they lie on the face for as long as the player stands there. The fittings are read in the raft's own list too, the sail pulls with no breeze as well, and "Sal de noche" only answers the row above it. A prompt with room for all of it says all of it, so a phone with small letters and a computer read what they did.
