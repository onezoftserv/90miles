## 1. The four messages

- [ ] 1.1 `Crossing`: `receive_steer` loose; `_steer_heard_s`, raised by `receive_steer`, by `receive_state` and by the snapshot in `restore`; a place that is older is dropped, one that is equal is taken (design D1). The place inside a `receive_state` and inside the snapshot is read in `apply_play`, which is told the message's time and skips only `steer` when it is older.
- [ ] 1.2 `HeavyLoads`: `receive_spots(spots, step)` loose, `receive_load(..., step)`; each `HeavyLoad` keeps the last step heard, -1 before the first `receive_load` (design D2). `HeavyLoads._changed`, `_send_all` and `advance` send the step.
- [ ] 1.3 `Cangrejos`: `show_crabs(peers, spots, items, step)` and `request_walk(toward, number)` loose; the host's last number of each peer, forgotten with the player (design D3, D4).
- [ ] 1.4 Import, smoke and GUT pass.

## 2. Tests

- [ ] 2.1 `test_lo_dicho_tarde.gd`: each scenario of the spec by calling the message's own check with the late one last, with no connection and no waiting; the list of modes (design D5); a number that is not finite, negative or enormous.
- [ ] 2.2 `test_lo_dicho_tarde_solo.gd`: exactly 1 player, offline, drags a find to the raft, and `HeavyLoads.sent_count` stays 0.
- [ ] 2.3 The tests that call these messages by hand get the new argument: `grep -rn "receive_load\|apply_load\|receive_spots\|show_crabs\|request_walk\|receive_steer" game/tests`.
- [ ] 2.4 Host and client in two windows: a drum dragged by one and seen by the other, a raft paddled, a crab walked.
- [ ] 2.5 `docs/v2/steam.md` (Q5: built), `docs/v2/README.md`, its row, `tasks/lo-dicho-tarde.md`.
- [ ] 2.6 Import, smoke and GUT pass.
