## 1. The wait

- [x] 1.1 `RestKeeper.State.WAIT`: taken, refused and ended by the spec's rules; the siesta counts for the pace and rolls into it.
- [x] 1.2 `Objective.raft_waits`: the rule the goal row reads.
- [x] 1.3 Lines, title, count and hints in both languages.

## 2. Checks

- [x] 2.1 `test_la_espera.gd`: 1 player, offline, on a bare session and on the first island.
- [x] 2.2 `test_rest_and_sleep_net.gd`: a host and a client.
- [x] 2.3 Played in the running game on island 2: 415 s of clock in 69 s.
- [x] 2.4 Import, smoke, `openspec validate`; the full suite in CI.
