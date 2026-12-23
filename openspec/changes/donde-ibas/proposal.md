## Why

After any cut of the line, half a second included, a friend's own player is thrown back 13 to 46 px (one to three tiles) on their screen, and after a freeze of the host of 2 to 5 s, 20 to 46 px. They saw themselves walk, and the game says they did not. A phone cuts out for half a second every few minutes.

The host never hears of the steps walked in the cut: a message carries the 8 newest intents, a seventh of a second, and the host's limits take at most 1.25 s at once.

## What Changes

- Movement intents travel in runs: a player who walks the same way for two seconds takes the room of one intent. So every message carries everything the host has not acknowledged (up to 16 runs, which is all of it for a player on the keys).
- Once the host has acknowledged nothing new for 0.1 s, messages carry all of it whatever its size, until the host has caught up.
- The host takes 2.5 s of a client's steps at once (it was 1.25 s): the 2 s a player walks on without a word from the host, and room for an uneven line.
- A client's upload while it walks falls from 100 to about 35 kbit/s.
- **Solo:** the player's own input is applied on its frame as ever; nothing is kept nor sent again.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: MODIFIED "Intent delivery" and "Per-peer rate limits".

## Impact

`game/scripts/net/`: `intent_runs.gd` (new), `player_net.gd`, `prediction_buffer.gd`, `peer_limits.gd`. In `coop_session.gd`, `submit_intents` takes one packed message instead of four lists. A network message changes, so the version check (`nos-entendemos`) keeps older copies apart.
