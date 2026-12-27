## Why

Read on 2026-12-27 in a whole run of the careful run bot, drawn picture by picture (seed 8812). On the rocky key the bot finished its raft on the second night, walked to it and never left. It stood there two whole days, with no squall about and no boat in sight, drank all it had and died of thirst.

An iguana had been cornered two tiles from the raft. Prey at bay comes after nobody and stays at bay for as long as it sees anyone. The bot steps away from it as from a crab, when it is within 2.2 tiles. So it stepped back, walked to the raft again and stepped back again, five times a second, and the launch asks for the button held for some seconds. Nothing is wrong in the game: a person holds the button and goes. But every table of wins the bot has played since the iguanas came counts such a run as lost, and numbers are decided on those tables.

The same run had a second stand, of eight minutes, in the garden of the dark lighthouse. A boa lay on the straight way to a find inland. It rose, the bot stepped back, the boa sank, the bot came on by the same way and the boa rose again, until the errand ran out of time.

## What Changes

- The run bot steps away from prey at bay only out of the reach of its bite (one tile for the iguana, and a margin), not from 2.2 tiles as from a crab that comes after it.
- Beside a raft that can go now, not even that: it launches, for a bite costs less than staying.
- Once a boa or a crocodile has shown itself, the bot's way goes round its hole, where there is another way.
- What lies so near something that never leaves its place that the bot has stepped back from it for ten seconds is left for good, as what takes too long already is. The raft and its site never are.

The game does not change, and no number of it moves.

## Capabilities

### New Capabilities

### Modified Capabilities
- `build-verification`: two new requirements beside "The run bot makes room for a raft part": "Prey at bay never keeps the run bot ashore" and "The run bot goes round what never leaves its place".

## Impact

- `game/tests/helpers/run_bot.gd` (`_evade`, `_go_round`, `_dodged_enough`).
- Tests: `test_la_iguana_no_manda.gd` (one player, offline).
