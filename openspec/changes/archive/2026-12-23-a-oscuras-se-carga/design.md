## Context

`travel-fade` decided that the game never waits for a fade, so that a stuck one can never hold a run, and that the island loads in the same frame the crossing ends. The price is that the frame which builds the island is the fade's first: the screen shows the last picture of the sea until it is over.

## Decisions

1. **The host's travel waits for the host's own dark, and for nothing else.** `IslandTravel` already leaves the travel for after the frame; now it asks `is_dimming` again each frame, checks the party's state anew each time, and gives up asking after 1 s. Solo, the host is the player. In co-op a guest who rode the same crossing began the same fade at its end, so their screen is dark by then too, less the difference in lag. Rejected: waiting for every peer's screen, which puts the run in the hands of the slowest line; building the island over several frames, which is a large change to how a level is made.
2. **A restart after a capture and a release stay as they are**: they come from the capture's own scene, not from a movement.
3. **The phone's line, as it is**, for the start of a run. It costs four pictures and a third of a second of clearing, and the press is answered at once.
4. **Only the running game does so.** Tests make their own shells and expect a run in the same call.

## Reference games

Shattered Pixel Dungeon changes levels behind a loading scene with a line of text (`InterlevelScene`): borrowed as an idea, as `un-momentico` did. Brogue CE and DCSS build a level between two turns, with nothing moving. Don't Starve Together covers a change of world with a loading screen (wiki, "Loading Screens"). Nothing copied.
