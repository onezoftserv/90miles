# Design: la-aleta-se-fue

## References
- **Shattered Pixel Dungeon, Brogue CE, DCSS, Don't Starve Together**: a fix of a stale reference; no mechanic to compare. (`reference/` was not cloned for this change.)

## Decisions
1. **Dead means no pass.** Whoever drives the shark off by killing it earned at least what shooing it gives.
2. **One place reads the shark** (`_shark_of`), so a freed one is never cast again.
