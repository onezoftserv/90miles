# Proposal: suelta-a-tiempo

## Why

PR 188's four-player co-op check failed on island 6 with symptoms that pointed nowhere near its diff: client 1 swam at a spot far off the island and could neither hit a crab nor eat, nobody could build the raft, and after 220 s the host's own player stood 7,041 px from the site. The log shows the real story one island earlier. The crossings were named Crossing3 for crossing 4 and Crossing5 for crossing 5, so a Crossing4 ran that the script never started, and a frame noted during island 5's build already read island 6. On island 5 the site turned into the raft under the builders' hands and one client's next blind press (the script presses for 2.5 s at a time) reached the host as a fresh press on the finished raft, which launches after a 1 s hold. The party sailed off mid-build; island 6's beached raft passed for island 5's build; the script launched that raft as "crossing 5", which from the last island is the final crossing; and the script, counting a player at sea as ashore, played its island 6 steps on players who were still at sea.

The game is right: a raft launches after a 1 s hold, and a person whose prompt turns to the raft's mid-press lets go. The script is wrong twice: it presses longer than the launch hold where a raft can appear under it, and it calls a launched player ashore.

## What Changes

- The co-op run's build presses (the host's and each client's, while the raft site is built) last half the raft's launch hold, so a press that reaches the finished raft lets go before it can launch it, whatever the lag.
- The script checks that building the raft launched nothing (same island, no crossing started) and stops there with that reason if it did.
- A player launched by a route is not ashore for the script until the next island lands them.
- Each island starts calm. The script pins calm weather (no rolls), but a crossing's squall beat starts a squall that can outlast the landing, and the dolphins stay away in one: the next CI run had them refused at dawn on island 4 twice, the retry inside the same squall (main's own runs hit it on PR 186's).
- A checkpoint whose views differ takes them once more before it fails: the game runs on while views are taken, so a bite just before the host's view can still be on its way to a client (seen in a local replay: 80 health on the host, 85 on the clients).
- The raft's locker no longer messages the clients when a launch unloads it for the crossing. Every peer drops its raft at that same launch, and the message could reach a client after its raft was freed: the late joiner then logged "Node not found ... Session/Raft" and failed the run (PR 188's third CI run; main's own runs on 81d3848 and c9ad5e7 failed the same way).

## Solo

Not a game change: the co-op run check is multiplayer only, and solo is covered by the run bot's whole solo runs (unchanged). The script's own solo-free scope is in the build-verification requirement.

## Capabilities

- Modified: `build-verification` ("Co-op full run": two scenarios, a build that launches nothing and a player at sea who is not ashore).

## Impact

- Test code: `game/tests/manual/coop_full_run.gd`.
- Game code: `game/scenes/structures/raft_locker.gd` (`unload` sends nothing). Nothing a player sees changes: a client's raft leaves at the launch either way.
