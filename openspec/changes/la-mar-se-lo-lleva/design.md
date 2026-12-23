## What was wrong

The tide turns the live ground (`TideKeeper.live`) to shallows, and the ground's drawing follows it. What stands on the ground was laid out once from the island as it was built: `WildlifeView`, `GrowthView`, `TrailKeeper` and `BuriedCaches` never asked again. It was noticed only at the king tide, because the daily tide uncovers sand and covers none.

## Reference games

- **Shattered Pixel Dungeon** (`levels/Level.java`, `setCellToWater`): water poured on grass, high grass or embers replaces them, for good. Borrowed in part: what is low goes under. Rejected: for good; our tide leaves every day.
- **Brogue CE** (`Globals.c`, `FLOOD_WATER_SHALLOW` and its `DF_FLOOD_DRAIN`): a flood is a layer over the floor, and what was under it is there when it drains. Borrowed: this is what tracks, caches and grass do now.
- **DCSS** (`dgn-shoals.cc`, the Shoals' tide and `_shoals_tide_susceptible_feat`): the tide says which kinds of ground it may take, and plants that live in the water are laid apart. Borrowed: the mangrove's shoots stay.
- **Don't Starve Together** (wiki, "Birds", "Flooding" of the Shipwrecked world): birds leave when something comes at them and land again later; puddles cover the ground and dry. Borrowed: the sea is one more thing the birds leave for.

## Decisions

1. **The sea is a threat to an animal's spot,** handed to it like a crab or a patrol, from one side or the other so that not all go the same way. It keeps its own reaction time, its own way of leaving and its own calm before it comes back, so no new state is needed.
2. **Only low plants go under.** A shrub or a tree stands out of water that reaches the knees.
3. **A track and a cache wait under the water; the tide does not wash them away.** It would be truer to wash the tracks off, but this is a new player's first island, and it would take a find from one run in four with no way to know. The squall still washes tracks away.
4. **A last track is not found while the end of the trail is under water:** the hutía would be put there to swim.
5. **Read from the session's ground each frame,** a handful of cells: it holds for the king tide, the storm's surge and the last bar's flood alike, and nothing is sent.

## Solo

The test is one player, offline, on the first island of a run with the king tide.
