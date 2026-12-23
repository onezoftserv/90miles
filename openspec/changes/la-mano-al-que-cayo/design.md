## Reference games

- **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS** are played by one person on one machine: nothing in them asks which peer offers an action. Nothing taken.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, the wiki's "Controls"): what the action key would do is told on each player's own screen from what that screen knows, and the server decides. Our prompt already works that way; this puts the two points it lacked on every screen.

## Decisions

1. **The points are refreshed whole on a client**, with `_refresh_points` in place of `_refresh_play_points`: the same function the host runs, on the states the host sends (who is in the water, whether the deck is whole) and the bodies this peer draws. No second rule to keep in step.
2. **Before a leak.** The pull handle already outranks the other jobs (`pull_priority`); on a client it was simply not there.
3. **The mark goes over the plate**, not under the body: under it is the fallen friend. With no room over the words it stays where it was, for a mark on words is better than none.

## Solo

One player is always the host, so theirs was right; the test keeps it so (1 player, offline).
