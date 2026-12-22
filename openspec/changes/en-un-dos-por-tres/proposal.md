# en-un-dos-por-tres

## Why

"Seguir el viaje" makes the island that the run was left on inside the button's own call. On a late island that is seconds of a picture that stands still, with the button pressed and nothing said. Measured here, on a fast machine without a window:

| "Seguir" on | today | with this change |
| --- | --- | --- |
| the first island | 1.0 s | 0.3 s |
| the mangrove (island 4) | 2.2 to 2.7 s | 1.2 s |
| the last reef (island 6) | 5.2 to 8.2 s | 1.6 s |

Five seconds is also when Windows greys a window and writes that the program does not answer, so a player who comes back to their best run is told that the game has crashed. The same happens to the host of a co-op run kept for later, and to each friend who comes back to it, whose connection can drop meanwhile (coop-full-run found that on landings and moved those to a thread).

## What Changes

- The islands of a kept run are made on a thread from the moment the title shows. "Seguir" finds them made.
- Pressed before they are, "Seguir" waits behind a line in the game's voice ("Ya va, ya va: el mar todavía está en la cola..."), with the picture moving, and nothing pressed meanwhile does anything. The lobby of a co-op run kept for later does the same at "Empezar viaje".
- A friend who comes into that lobby has the island made on their own computer meanwhile.
- Nothing else waits for that island: not a new run, not a join, not leaving the lobby. Closing the game stops it at the end of its try.

## Impact

- Specs: `ui-shell`.
- Code: `KeptIsland`, `LoadWait`, `GameShell`, `IslandSource`, `IslandTravel`, `CoopSession.receive_kept_run` (two more values, so both sides must be of this version, as `NetVersion` already asks).
- The islands are the same, made by the same code from the same seed.
