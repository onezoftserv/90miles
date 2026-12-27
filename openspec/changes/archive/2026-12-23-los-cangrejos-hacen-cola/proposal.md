## Why

At nightfall on the first island a player waiting beside the raft went from 97 health to 2 in two and a half seconds: twelve land crabs pinched at once (run seed 5302, two players, the twin bars). The rules promise that whoever stands still is never killed by land crabs alone, and they count on one beach of six crabs. Crabs come out on every beach, though, and every one of them walks to the nearest food. On twelve seeds the first island had one to four beaches and the second three to six, so eighteen to thirty-six crabs. A new player is told to wait by the raft for the dark, which is just where this happens.

## What Changes

- No more land crabs than a pinch calls (the one that pinched and two more) pinch the same player at a time. One that finds no place goes on with its food, unless a pinch called it: that one keeps after the player and waits for a place.
- All the land crabs of an island together pinch one player as often in a night as one beach of them would: 18 pinches, 90 health. After that they leave that player alone, whatever has become of the crabs that pinched: the island counts, not the crab.
- The ship's rats run the same machine and keep the same turns.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `creatures-ai`: "Land crab night theft".

## Impact

`night_thief.gd`, `creature_world.gd` (`kin_of`), `threat_tuning.gd` (one new number, `thief_bites_per_player`). How many crabs come out, what one pinch costs, their pace and what they steal stay as they are. The host decides, as before, and nothing new is sent.
