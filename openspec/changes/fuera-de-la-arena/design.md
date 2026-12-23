## What was wrong

`SightingArt.shift_for` looks for the shortest step out that leaves the hull on water. It read `session.terrain`, which carries the tide of that moment, and `RouteSightingLook` asks it once, when the boat comes into view. Under a king tide the sand is shallows, so the step was none. Two hours later the sand is back and the boat has not moved. At high tide it was the same in small with the band the low tide dries.

## Reference games

- **DCSS** (`dgn-shoals.cc`, `_shoals_apply_tide_at`): the tide changes the ground under what lies there, and each thing is looked at again as the water moves. Rejected for a boat: it would slide about while people walk up to it.
- **Brogue CE** and **Shattered Pixel Dungeon** have no tide and no boats. Nothing to take.
- **Don't Starve Together** (wiki, "Boat", "Ocean"): the shore never moves, so a boat that floats goes on floating. Borrowed: the player's idea of a boat at anchor is that it stays put.

## Decisions

1. **Read the ground at its driest.** The built ground, which `RaftBed` already reads for the raft, plus the cells the tide dries at times (`GridTerrain.tidal`). It is the same on every screen, whatever the tide was when a friend joined.
2. **One look, not one a tide.** The boat could be moved again whenever the water does. It would jump, and a boat at anchor does not.
3. **The rest stays.** The reach of each boat, the docks it keeps clear of and the step it takes when nothing is all water.

## Solo

Both tests are one player, offline: the shipped sandbar with the sea over its beach, and every carrier that keeps off, high tide and low.
