# Proposal: los-mangles

## Why

`docs/GAME_DESIGN.md` says the high tide floods mangrove paths, and TASKS (wave 3, open) says the mangroves do not follow the tide. On the mangrove key (`mangrove_maze`, el-manglar) the roots stay the same at every hour.

## What changes

- `TideBand.mangrove_rim(built, tiles)`: the mangrove cells within `tiles` steps of the sea. Ground within a tile of anything standing on the island, a route's start (the skiff) or a POI keeps its roots dry.
- `TideTuning.mangrove_flood_tiles` (1): at high tide, and under a king tide, the rim is wading water (SHALLOWS) on the live ground. The low tide gives the roots back. The creatures' grids and `_unstick` follow it, and the rim is tidal ground, so nothing is built on it.
- `test_ramon_manglar` now compares Ramón's boat with the drawn ground, where every sighting is placed. The live ground's high tide can flood a rim cell nearer to him.

## Capabilities

### Modified
- `weather-daynight`: tides (the mangrove's rim).

## Impact

`TideBand`, `TideTuning`, `tide_tuning.tres`, `TideKeeper`. Nothing sent: every peer finds the same rim from the layout and reads the tide off the one clock. The mangrove-lane run bot (`--heading=mangrove_maze+main`, careful and novice solo, seeds 1-20) is unchanged: careful 11/20 both ways, novice 0/20 with the same causes.
