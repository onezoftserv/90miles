# Design: el-rebote

## References

- **Don't Starve Together** (the owner's ask for its animation patterns; no wiki page documents its animation timing, so the details here are [unverified] and from the game as played): actions wind up and release with a squash, a hit makes the figure flinch, and idle characters breathe and fidget. Borrowed: a flinch on a hit, a bend to pick up and a breath while idle, as a spring on one scale instead of drawn frames. Rejected: idle fidgets (they need drawn frames per look).
- **Shattered Pixel Dungeon** `sprites/HeroSprite.java` (`idle` animation: two frames at 1 fps) and `sprites/CharSprite.java` (`jump`, `flash`): an idle body alternates two frames, a stepped breath; a hit is a flash. Borrowed: the stepped breath (our two "frames" are the figure and the figure one pixel taller).
- **Brogue CE** and **DCSS**: ASCII and tiles with no per-actor tweening; nothing to borrow for this.

## Decisions

- D1. One spring share, not separate x and y springs: the width follows the height (80% of the squash), so the figure keeps about its area.
- D2. The pivot is the feet line (4 px under the body's origin): the sprite is moved by 4 × (1 - scale.y), so the feet never leave the ground.
- D3. A use is read from thirst or hunger rising 3 or more in one frame, which every peer sees from the synced meters, so a teammate's drink nods on every screen without a new message.
- D4. `TakeFly` calls `bounce_take()` by name on the target's `Look`, so the take flight stays free of the look's type.
