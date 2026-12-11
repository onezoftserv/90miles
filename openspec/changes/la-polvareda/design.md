# Design: la-polvareda

## References

- **Don't Starve Together** (the owner's ask for its animation patterns; no wiki page documents footstep effects, so this is [unverified] and from the game as played): running characters leave small dust puffs at their feet. Borrowed: puffs at the heels while running. Rejected: per-surface effects (splashes, leaves), which would need a terrain lookup and new art.
- **Shattered Pixel Dungeon** `effects/Speck.java` (short-lived particles that rise and fade) and `effects/CellEmitter.java`: small one-shot particles placed at a cell. Borrowed: a puff that rises a few pixels and fades over well under a second.
- **Brogue CE** and **DCSS**: no per-step particles; nothing to borrow.

## Decisions

- D1. A plain `_draw` of squares, not a `GPUParticles2D`: two to four puffs at a time, whole pixels, and testable headless through `puff_count()`.
- D2. World positions: the node moves with the body, but each puff stores where it was kicked up and is drawn with `to_local`, so it stays behind.
- D3. Puffs are drawn at rounded positions and step from 3 px to 2 px to 1 px by thirds of their life, never scaled smoothly (pixel art at native resolution).
- D4. The heels are 3 px under the body's origin and 4 px behind the direction of motion, alternating 3 px to either side.
