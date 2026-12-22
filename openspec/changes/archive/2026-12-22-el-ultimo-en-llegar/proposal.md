## Why

The second pass of the 2026-12-21 review reproduced five faults at the edges of a run:

- The secret cay keeps the last reef's norte: no sun for the still, and a crossing up to 6 stages rougher.
- A heavy find that sails with the raft vanishes if the raft lands on the secret cay.
- A raft lost at sea still delivers its heavy find, though its locker is lost with it.
- A friend who joins while the host reads the summary lands alone on the dead run's island.
- A player who reconnects after the party was returned by the cutter is told they landed, and banks the win.

## What Changes

- Building an off-graph island calms the norte.
- A heavy find follows the raft: ashore where it comes ashore, lost when it is lost.
- Joining after the end waits in the lobby for the rematch.
- The world state tells a joiner that the run ended without a landing.
- **Solo:** the first three are solo faults too and are tested with 1 player offline.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `player-movement`: MODIFIED "Delivering a heavy find".
- `weather-daynight`: ADDED the secret cay's calm.
- `coop-networking`: ADDED two requirements.

## Impact

`scripts/interaction/heavy_loads.gd`, `scripts/levels/island_travel.gd`, `scenes/levels/sandbar_island.gd`, `scenes/net/coop_session.gd`, `scenes/shell/game_shell.gd`; a new world state key, `ended`.
