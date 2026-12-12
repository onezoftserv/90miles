# Tasks: coop-full-run

- [x] `tests/manual/coop_full_run.tscn`: host and client processes, the lobby to the summary, every island and crossing
- [x] Client actions through its own messages: kill a crab (and a moray from island 3), strike el tigre, pick up, eat, revive the host with a suero, hand over a rope, quit and rejoin mid-run, build, launch
- [x] Checkpoint snapshots from both peers and the host's comparison
- [x] `tools/net/coop_full_run.sh` and the CI job (seed 1)
- [x] Fix: a client counts the kills the host shows it, so its album keeps them (`test_la_pelea_net.gd`)
- [x] Fix: a joiner or a player back in the run hears the run's kills so far (`test_la_pelea_net.gd`)
- [x] Fix: the next island is generated on a worker thread ahead of the travel (`test_island_prepare.gd`, solo)
- [x] Fix: ENet's timeout raised to 15–30 s on both ends of every connection
