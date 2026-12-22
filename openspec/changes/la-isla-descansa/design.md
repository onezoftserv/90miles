# Design

## Decisions

- **D1 Asked every tick, not told.** `IslandRest` asks each tick whether somebody alive is on the island: riding no crossing and not waiting past one. Launches, landings, deaths, drops and joiners all change the answer with no signal of their own.
- **D2 Stopped, not removed.** A creature's `process_mode` is turned off, so it keeps its place and state if somebody comes ashore.
- **D3 The patrol never stops.** What it finds after a launch may go on the run's record, so boats and soldiers go on.
- **D4 The host only.** A client cannot tell the island's creatures from the crossing's, runs no brains, and already redraws what is off its screen 8 times a second.
- **Rejected: freeing the island at launch.** A split party still needs it.

## Measured

Same container, seed 1, headless, at 22:00, four players:

| | before | after |
|---|---|---|
| at sea from reef 5, mean frame | 11.8 ms | 8.9 ms |
| at sea from the mangrove (island 4), mean frame | 8.2 ms | 7.4 ms |

## Reference games

No mechanic is designed here, so Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
