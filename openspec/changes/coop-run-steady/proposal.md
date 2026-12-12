## Why

The four-player co-op run (CI job `coop`, coop-party-run) went red on main in three ways:

- **A client got the locker's message for a raft it had already freed.** At a launch the host tells every client first (the departure, so their crossing exists), then empties the raft's locker for the crossing and sent the emptied locker to everyone. A client that freed its raft before that later packet landed found no node for it: three engine errors (client 1 on PR 191's first run, 90d73fb). `test_escape_routes_net` reproduces it by freeing the client's raft on the departure.
- **A joiner got a message for a raft it did not have.** A player joining mid-run starts on the island it loaded itself and builds the host's island from the join reply. In the window between connecting and that reply, the host's raft (locker, stove, state) and raft-site messages went to every connected client, the joiner included, naming `Session/Raft`, which the joiner did not have yet: three engine errors on that client (seen on 81d3848 and c9ad5e7). `test_el_cajon_net` reproduces it.
- **A squall at dawn turned the dolphins away.** A squall warned at sea falls on the island the crossing reaches (120 s, then a clear brisa); the dolphins pass only under a clear sky, and the run's one retry came before the squall ended.
- **One health difference at arrival.** On one run a rejoined player's health differed between the host (66.5) and all three clients (71.5) at island 4's arrival view; the next view on the same island agreed. The view was taken during the clients' long island-making frames, when the last unreliable StateSync packet had not landed.

## What Changes

- **Fix**: emptying the locker for a launch sends nothing; every client drops its raft on the departure.
- **Fix**: a node of the island (raft, raft locker and stove, synced build sites) sends its own messages only to clients with a player in the run (`CoopSession.run_peers`). A joiner asks for that state once it has built the host's island, as before.
- **Run script**: the dolphins step waits out a squall (and any warned weather) before it sets the dawn; a view that differs is taken again 2 s later and only a difference that stays fails.

## Impact

- `game/scenes/net/coop_session.gd` (`run_peers`), `game/scenes/structures/raft.gd`, `raft_locker.gd`, `raft_stove.gd`, `build_site.gd`.
- `game/tests/manual/coop_full_run.gd`.
- Tests: `test_el_cajon_net.gd` (a joiner without the raft gets no raft message), `test_escape_routes_net.gd` (a raft launched with its locker sends nothing late).
- Solo: no clients, nothing sent; unchanged.
