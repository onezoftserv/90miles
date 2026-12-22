# el-motor-al-lado: the outboard lying by the raft goes on it

## Why

Playing the shipwreck reef as one whole island (2026-12-22), a lone player who raised the freighter's outboard and dragged it up to the raft before opening *Motor en la popa* could not fit it on three seeds out of six. The motor goes into a job only while somebody carries it (`HeavyLoads._deliver`). Lying half a tile from the job, it can no longer be taken hold of either: the job stands nearer and wins the press, says the motor is missing, and nothing moves. The player stands beside the very thing the prompt asks for. The drum (*Tanque de flote*) has the same fault.

## What Changes

- A press at an unfinished build site or raft job also puts in the heavy finds it still needs that lie within a hold's reach of it, as the presser's deposit. A find in somebody else's hands stays in them.
- Carrying one up to an open job still delivers it with no press, as before.

## Capabilities

### New Requirements

- `player-movement`: "A heavy find already at the site", beside "Delivering a heavy find", which stays as it is.

## Impact

- `game/scripts/interaction/heavy_loads.gd` (`hand_in`), `game/scenes/structures/build_site.gd`, `game/scenes/structures/raft_job.gd`.
- No new message: the find's use-up and the job's deposits already reach every peer.
- Tests: `test_lo_pesao.gd` (one player offline, and two), `test_raft_job_net.gd` (host and client).
