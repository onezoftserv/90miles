## What was wrong

`IslandSource._key` held the seed, the chain, the stop, the stage and the tables, but `IslandShapes` and `ParajeDeck` also ask `Journey.holds` which stops may be of the same chain. A test that swaps the journey (`Journey.use`) leaves the reef of its third stop in the cache, made on the thread while the party was still on the second, and the next test with seed 1 is handed it.

## Reference games

- **Shattered Pixel Dungeon** (`Dungeon.java`, `seedForDepth`): a level comes from the run's seed, its depth and its branch, and nothing else. Borrowed: whatever decides an island is in its key.
- **Brogue CE** (`RogueMain.c`, `initializeRogue`): each level's seed is drawn once, at the start of the run. Nothing taken: our islands are made one ahead.
- **DCSS** (`dungeon.cc`, `builder`): a level is made on arrival and saved, never kept by key. Nothing taken.
- **Don't Starve Together** (wiki, "World Generation"): the world is made once. Nothing taken.

## Decisions

1. **In the key, not cleared in `Journey.use`.** Clearing the cache there would work too, but the key is where the next reader looks for what an island depends on.

## Solo

The test has one offline player's islands, for two journeys and one seed.
