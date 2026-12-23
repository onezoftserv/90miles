# Design: de-cangrejo-con-el-dedo

## Reference games

- **Shattered Pixel Dungeon** draws a button only while it does something: `AttackIndicator` and `LootIndicator` (`ui/`) come and go with what is near the hero. Borrowed, and it is what the glass already did with a living player.
- **Brogue CE** dims the entries of its bottom bar that do nothing now (`initializeButtonState`, `Buttons.c`). Not borrowed for the arrows: two bright circles either side of a name read as "press me", so with nobody to go to they are not there.
- **DCSS**: the dead only read. Nothing to take.
- **Don't Starve Together**: a dead player goes on as a ghost that haunts things ([Ghost](https://dontstarve.wiki.gg/wiki/Ghost)), with the same one action as always. Borrowed: what the dead can do has its button where the hand already is, not in a new place.

## Decisions

**D1. The one who knows says so.** `AnimaControl.offers_crab` is the same question that the line asks before it names the button (`Cangrejos.may_come`, or already a crab), so the words and the glass cannot part again.

**D2. The arrows ask what the line asks**, `SpectateView.has_choice`, and are put away while the player is a crab, when the view stays with the crab.

**D3. Pictures and not a new action.** `slot_prev` and `slot_next` are not given a picture in `TouchNames.ACTIONS`: "Controles" reads that table and would then list two buttons that play does not have.

**D4. `glass()` and not `on`.** A gamepad in hand on a phone dives as on a computer: the hint asks what `PlayerInput` asks.
