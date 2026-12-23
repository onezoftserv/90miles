## Context

`PoiLooks.decor_id` takes a catalog and falls back to `GameState.content`. `IslandLayout.build` had none to give it, and runs on the thread from the generator, the dresser, the text writer's check and the paint made ahead.

The other things a worker reaches were followed. That fallback was the only use of an autoload without the thread's catalog. The static data the thread reads (`IslandGrowth`, `IslandShapes`, `Journey`, the terrain and shelter art) is loaded on the main thread by the time a run prepares an island, and only read; what the thread hands back goes through mutexes.

## Decisions

- **D1. `IslandLayout.build` takes an optional catalog**, like the other catalog readers. Rejected: loading every POI into `GameState.content` at startup, which leaves the thread reading a Dictionary that is not its own.

## References

- This only restores a rule already decided (coop-full-run: the thread reads its own copy), so nothing is borrowed from or rejected from Shattered Pixel Dungeon, Brogue CE, DCSS or Don't Starve Together.
