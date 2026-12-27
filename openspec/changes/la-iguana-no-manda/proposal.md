## Why

Read on 2026-12-27 in a whole run of the careful run bot, drawn picture by picture (seed 8812). On the rocky key the bot finished its raft on the second night, walked to it and never left. It stood there two whole days, with no squall about and no boat in sight, drank all it had and died of thirst.

An iguana had been cornered two tiles from the raft. Prey at bay comes after nobody and stays at bay for as long as it sees anyone. The bot steps away from it as from a crab, when it is within 2.2 tiles. So it stepped back, walked to the raft again and stepped back again, five times a second, and the launch asks for the button held for some seconds. Nothing is wrong in the game: a person holds the button and goes. But every table of wins the bot has played since the iguanas came counts such a run as lost, and numbers are decided on those tables.

## What Changes

- The run bot steps away from prey at bay only out of the reach of its bite (one tile for the iguana, and a margin), not from 2.2 tiles as from a crab that comes after it.
- Beside a raft that can go now, not even that: it launches, for a bite costs less than staying.

The game does not change, and no number of it moves.

## Capabilities

### New Capabilities

### Modified Capabilities
- `build-verification`: a new requirement beside "The run bot makes room for a raft part", "Prey at bay never keeps the run bot ashore".

## Impact

- `game/tests/helpers/run_bot.gd` (`_evade`).
- Tests: `test_la_iguana_no_manda.gd` (one player, offline).
