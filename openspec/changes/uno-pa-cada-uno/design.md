# Design: uno-pa-cada-uno

## References
`reference/` was not cloned for this change. Shattered Pixel Dungeon, Brogue CE and DCSS are for one player and send nobody to a friend; Don't Starve Together (`docs/REFERENCE_DST.md`) shows who has fallen and leaves it to the players who goes. Nothing is borrowed.

## Decisions
- **D1, every screen deals the same.** The seconds left, the cups and the cells are the ones each peer already holds; ties go by peer id.
- **D2, the site keeps the place.** `CoopSession.player_rebound` fires on every peer, so each replaces the id in its own `BuildSite.turns`.
- **D3, count when it breaks.** `HurricaneKeeper.has_broken` is the moment `came_in` was told on this peer, on a client after the host's word.
