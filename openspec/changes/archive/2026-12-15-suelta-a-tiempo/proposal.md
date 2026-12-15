# Proposal: suelta-a-tiempo

## Why

PR 188's four-player co-op check failed on island 6 with symptoms that pointed nowhere near its diff: client 1 swam at a spot far off the island and could neither hit a crab nor eat, nobody could build the raft, and after 220 s the host's own player stood 7,041 px from the site. The log shows the real story one island earlier. The crossings were named Crossing3 for crossing 4 and Crossing5 for crossing 5, so a Crossing4 ran that the script never started, and a frame noted during island 5's build already read island 6. On island 5 the site turned into the raft under the builders' hands and one client's next blind press (the script presses for 2.5 s at a time) reached the host as a fresh press on the finished raft, which launches after a 1 s hold. The party sailed off mid-build; island 6's beached raft passed for island 5's build; the script launched that raft as "crossing 5", which from the last island is the final crossing; and the script, counting a player at sea as ashore, played its island 6 steps on players who were still at sea.

The game is right: a raft launches after a 1 s hold, and a person whose prompt turns to the raft's mid-press lets go. The script is wrong twice: it presses longer than the launch hold where a raft can appear under it, and it calls a launched player ashore.

## What Changes

- The co-op run's build presses (the host's and each client's, while the raft site is built) last half the raft's launch hold, so a press that reaches the finished raft lets go before it can launch it, whatever the lag.
- The script checks that building the raft launched nothing (same island, no crossing started) and stops there with that reason if it did.
- A player launched by a route is not ashore for the script until the next island lands them.
- Each island starts calm. The script pins calm weather (no rolls), but a crossing's squall beat starts a squall that can outlast the landing, and the dolphins stay away in one: the next CI run had them refused at dawn on island 4 twice, the retry inside the same squall (main's own runs hit it on PR 186's).
- On a crossing the cutter sweeps, the riders lie flat (tied) from the launch until its pass is over, as a careful party does. The check is about replication, not the ram: the next CI run's final crossing rolled a sea whose last pass rammed the raft, and the run ended as `devuelto`, on the host only (devuelto-para-todos fixes the game's side, so every peer now ends it that way).
- The same runs showed two more failures, a raft message reaching a late joiner after its raft was freed and a view taken while a step was in flight; coop-run-steady (#191) fixed both, so this change leaves them to it.

## Solo

Not a game change: the co-op run check is multiplayer only, and solo is covered by the run bot's whole solo runs (unchanged). The script's own solo-free scope is in the build-verification requirement.

## Capabilities

- Modified: `build-verification` ("Co-op full run": two scenarios, a build that launches nothing and a player at sea who is not ashore).

## Impact

- Test code only: `game/tests/manual/coop_full_run.gd`.
