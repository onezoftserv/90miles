## Why

Players will ask what computer the game needs. Held to two slow cores of a Windows laptop, standing in for an old one, the last reef at night with four players fell to 8 to 17 pictures a second. Two things did the same work over and over there:

- Every tall picture (a house, a mast, a boat) went through every creature, person and pick-up of the island twice a frame to see who stands behind it, also when the picture was nowhere near the screen: 2.0 ms a frame.
- Every creature asks several times a step who it may go for. Each ask went through all the children of the session, once a player, to see whether that player was at sea: about 1.9 of the 5.5 ms a frame that 63 creatures cost.

## What Changes

- **A picture off the screen looks for nobody behind it**, and one on it asks where a thing is before anything else about it.
- **Who is at sea is asked of the crossings alone**, not of every child of the session.
- The scene goes from 15.1 to 12.0 ms a frame (`perf_probe`, reef_traps 6, four players, 22:00). No rule, message or picture changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: added "A picture off the screen looks for nobody".
- `crossing`: added "Who is at sea is asked of the crossings".

## Impact

- `scenes/art/see_through.gd`, `scenes/crossing/crossing.gd`.
- Tests: `tests/unit/test_computadora_humilde.gd`. `tests/manual/screen_probe.tscn` can now replay a seed at a tile, second by second, and at the pace of the night asleep.
