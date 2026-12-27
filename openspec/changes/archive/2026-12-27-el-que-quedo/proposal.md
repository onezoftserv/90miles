## Why

Since `a-solas` a player with nobody else in the run is a fifth thirstier, and the night takes nothing off it. Its text says that the last one left of a party goes on as the party did. The game looked at who stands in the run at that moment, and a friend who dies and closes the game is taken out of it 90 seconds later. So the one who stayed, who has just lost a friend, also began to thirst a third faster at night, and nothing on the screen said why. The same went for a group's kept run while the friends had not come back in.

## What Changes

- Whoever has had company in a run is not alone in it: a friend who died and left the game, one who is gone for good, and one who has not come back yet to a kept run all count.
- No number of the difficulty check changes, and nothing changes for whoever starts and plays alone.

## Capabilities

### New Capabilities

### Modified Capabilities
- `survival-meters`: "Thirst", who is alone.

## Impact

- `game/scenes/net/coop_session.gd` (`had_company`), `game/scripts/run/party_save.gd`, `game/scripts/run/party_save_keeper.gd`, `game/scenes/player/player.gd`.
- Nothing new is sent. A kept group run holds one word more, whether anybody but the host was ever in it; an older file without it goes by the names it holds.
- Tests with exactly 1 player, offline, and with a friend who leaves.
