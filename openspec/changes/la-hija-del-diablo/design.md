## Reference games

- **Shattered Pixel Dungeon** (`actors/blobs/StormCloud.java`): a storm's cell is wet from the turn it is drawn. Not borrowed as a rule: our warning is drawn so that the player can make ready, and half a minute of free cooling would be a gift with every noon squall.
- **Brogue CE** (`Time.c`, `updateEnvironment`) and **DCSS** (`cloud.cc`, `CLOUD_RAIN`): what the player sees over a cell is what it does. That is the rule broken here, and saying it is the cheaper half of keeping it.
- **Don't Starve Together** (wiki "Rain", "Overheating"; `docs/REFERENCE_DST.md`): the character says aloud what the sky is up to, and that is how a newcomer learns it. Borrowed: the player's own voice, in our own words.

## Decisions

1. **A line and not a rule.** Stopping the sun with the first drop was the other way. It would move the still, the sunburn and the difficulty (measured only today) for thirty seconds that are already the player's cue to find a roof.
2. **It says that the sun still burns**, all four of them: a joke that leaves the player standing there would be worse than none.
3. **Only where the picture and the rule disagree**: at noon, in the open, on land or on a deck, with the drizzle drawn. `StormRamp.first_drops` reads the same steps as the drizzle (`StormOverlay.rain_alpha`), and a test holds the two together.
4. **Once a run**, in turn after whatever the player is saying (`acaba-de-decirlo`), and the line this player heard longest ago (`con-otros-ojos`).

## Solo

With 1 player, offline, the same: the tests run with one. With friends each hears it from their own player only.
