## Why

When a party splits and the last rider still at sea dies while the others already wait on the next shore, the next island loads and the old one takes the crossing with it. The game's list of crossings under way kept the freed one for the rest of the run. Whoever walks that list stops on it with a script error: the run bot did, 831 times in one four-player run (seed 5), and from there on it measured nothing, so the four-player numbers of such runs were wrong.

## What Changes

- Loading an island forgets every crossing that left the one before.

## Impact

- Specs: `escape-routes` ("Split parties").
- Code: `game_shell.gd`, one line. Nothing a player sees changes; the run bot's four-player runs are measured to their end.
