# Proposal: los-charcos

## Why

TASKS (wave 3, open): "tide pools ... do not follow the tide". `docs/ISLANDS.md` lists tide pools with crabs and sets them at "low tide only", and `docs/ITEMS.md` has crabs from "beaches at night, tide pools". In the game a tide pool is a drawn pool of shallows that never changes and holds nothing.

## What changes

- `TideTuning` gets a "Tide pools" group: `pool_catch_id` (`crab_raw`), `pool_catch_count` (1), `pool_catch_chance` (0.2), kept apart so the difficulty pass can tune it.
- On the host, each time the tide turns low (and no king tide holds the water in), each tide pool not already holding its catch rolls the chance and may get one raw crab as a pick-up in the pool. When the tide turns high, every catch left in a pool is taken back.
- The pools roll their own dice, seeded beside the cave cache's, so the cache's rolls do not change.

## Capabilities

### Modified
- `weather-daynight`: tides (tide pools).

## Impact

`TideTuning` (three fields and a check), `tide_tuning.tres`, and `TideKeeper` (`pools`, `_turn_pools`, counters). Pick-ups go through `CoopSession.spawn_pickup`, so clients see them as they see any pick-up. Run-bot bands (careful and novice solo, seeds 1-20, `--sight=11`) are the same with and without it: careful 8 of 20, novice 0 of 20, with the same causes and lengths. The bot does not go for them.
