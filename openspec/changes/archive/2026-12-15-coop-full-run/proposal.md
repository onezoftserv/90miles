# Proposal: coop-full-run

## Why

Nobody had played a host plus a client through a whole run since combat, the moray, the tiger, the jellyfish, the barracudas, the bigger islands and la práctica landed. The co-op tests in `tests/unit/*_net.gd` run every peer in one process (`NetHarness`), so the peers share the autoloads (`GameState`, `WeatherManager`) and one clock; a bug that only shows when the client is its own program cannot show there. The last two-process script (`island_pressure_coop_run.gd`) covered the sandbar and one crossing, and no longer passes: the raft's inputs now scale with the party.

## What Changes

- **`tests/manual/coop_full_run.tscn`**: two headless Godot processes, host and client, play the real game shell over UDP on localhost from the lobby to the summary, through all six islands and every crossing. On each island the client's player acts through its own messages: it kills a land crab (and a moray from island 3), lands three blows on el tigre on island 5, picks up a rope, eats a mango, on island 2 stands the host's downed player up with a suero and hands them a rope, on island 3 quits to the title and joins again (its player must come back with what it carried and learned), helps build the raft, and launches it. At every stop both processes write what they see (players, meters, statuses, inventories, skills, creatures and the tiger's health, pick-ups, the build, the raft, the crossing, the kills) to a shared folder and the host compares them. The first two crossings are short and quiet; the rest are the rolled seas. Hooks on the host stand in for what a player cannot reach quickly (items in hand, standing somewhere, no patrol), and every hook is printed.
- **`tools/net/coop_full_run.sh`** starts both and fails when either fails.
- **CI**: a second job, beside the GUT job, plays the whole run with seed 1 on every push and pull request.
- **Fix, a client's album kills**: the album keeps the run's kills from the run record, which only the host filled, so a client's album never kept a kill, even its own. The host's kill message now names the kind and each client counts it.
- **Fix, the travel freeze that dropped the client**: a late reef (islands 5 and 6) takes 1.7 to 6.6 s to generate (several attempts each), and it was generated in the frame of the travel on every peer at once. Under load both games froze for over 6 s and ENet dropped the client ("host lost") at the island 5 travel; once, with no drop, the client missed every spawn after it. The next island now starts generating on a worker thread as soon as the party lands on the one before (`IslandSource.prepare`, from `IslandTravel`), so the travel reads it from the cache. ENet's timeout is also raised from its 5 s minimum to 15 s on both ends (`NetPeers.set_lenient_timeout`), so a peer frozen for a few seconds is not taken for one that left.
- **Fix, kills after a rejoin**: a client that joins or comes back mid-run starts with an empty record, so the kills before it were lost to its album. The host now sends the run's kills with its join reply (`CoopSession.receive_kills`, checked: known kinds, sane counts, at most 64 kinds).

## Solo

Nothing here changes solo play. The album fix runs on clients only; a solo player is the host and counts its kills as before (`test_el_album.gd`). The full run is by nature a two-player check; solo whole runs are the run bot's (`test_run_bot.gd`).

## Calls made without the owner

1. Kills count for everyone in the run, not only for the player who struck the blow: the host already counted every player's kills in its record, so each client now keeps the same list. A per-player kill list would need a new message and was not asked for.
2. The CI job runs the whole run, not two islands: it runs in parallel with the GUT job and takes about 15 minutes.
3. 15 s rather than more: a host that is really gone is noticed 10 s later than before, and the disconnect rules (downed while dropped, the rejoin window) already wait longer than that.
4. The old `island_pressure_coop_run.gd` is left as it is (a record of that change's checks); the new run covers its ground with the party-scaled raft.
