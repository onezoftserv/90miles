## Reference games

- **Shattered Pixel Dungeon**: `Shopkeeper.java` sells to whoever stands before him, with no first talk asked. Borrowed: what opens the shop is the talk you have just had.
- **Brogue CE** has no traders (its vaults are taken from, not bought from); nothing taken.
- **DCSS**: `shopping.cc` opens the shop from the cell it stands on, with no talk; the same idea.
- **Don't Starve Together**: `docs/REFERENCE_DST.md`: the Pig King takes what whoever stands there holds out, with nobody "met" first. The same idea.

## Decisions

1. **One question** (`NpcKeeper.has_talked`) that the trade and the choices both ask, rather than marking the player as met in his ordinary talk: that would lose the greeting and the favour on the first reef, which the spec keeps on purpose.
2. **By island**: a talk at the boat counts on that island only, as the talk itself is kept.

## Solo

One offline player buys the rope at the cove; that is the test.
