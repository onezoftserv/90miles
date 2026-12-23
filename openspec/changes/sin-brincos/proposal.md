## Why

Whoever joins a friend's game sees every animal and every companion move in ten steps a second, on any line, the same house included: a dog that runs jumps 9 px at a time, about 450 times a minute, and stands still between jumps. On a phone's line it stops for up to 0.4 s and jumps up to 33 px, and the friends stutter too. The host sees all of them move smoothly. Measured with `tools/net/bad_line.py`, two copies of the game with a relay between them that delays, shuffles and loses packets.

## What Changes

- On a client, animals, companions and teammates are drawn every frame along the places the host had them, by the host's clock: each state the host sends says at which of its physics steps it was true.
- How far behind the host they are drawn follows the line: 0.075 s on an even one, up to 0.25 s on an uneven one. It was 0.1 s for teammates always, and nothing at all for animals.
- Past the newest state (one late or lost) they carry on along their way for up to 0.15 s, and an error is let go of in a few frames. A landing or a drop at another beach stays a jump.
- The host sends an animal or a companion 20 times a second while anything of it changes, and twice a second once it rests. It was 10 times a second always. A patrol boat on its loop, which every peer runs by itself, counts as resting.
- **Solo:** nothing is sent and nothing is drawn late; the one player's animals are where they are.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: MODIFIED "Host authority" (how teammates are drawn); ADDED "What the host moves is drawn by the host's clock" and "What stands still costs little".
- `art-pass`: MODIFIED "Creature motion on every peer" (the rate a client receives).

## Impact

`game/scripts/net/`: `host_clock.gd`, `net_motion.gd` and `sync_pace.gd` (new), `snapshot_interpolator.gd`, `player_net.gd`. `creature.gd`, `companion.gd`, `patrol_view.gd`, one property more in `player.tscn`, two lines in `coop_session.gd`, one in `island_arrival.gd`. The states a client is sent change, so copies of different versions do not play together; the version check of `nos-entendemos` already says so to the player. `tools/net/bad_line.py` and `game/tests/manual/bad_line.gd` (new) measure it, over a `tools/net/udp_relay.py` that can now lose packets in runs, cut the line, hold it and limit the upload.
