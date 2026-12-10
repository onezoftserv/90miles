# Tasks

Built on 2026-12-10 without waiting for owner answers; the calls are in proposal.md "Calls made without the owner".

- [x] 1. `recipes/raft_relleno.tres` and its entry in `RaftFittingsLook.PIECES`. Verified by `test_relleno_de_goma.gd`; `test_raft_fittings.gd`, `test_raft_list.gd`, `test_raft_chip.gd`, `test_crossing_fittings*.gd` unchanged.
- [x] 2. `FloatRow`, `FloatTable`, `floats.tres`, `Flotador`.
- [x] 3. The three call sites: `PlayerBody` swim speed, `Crossing._swim`, `RescuePoint.hold_time_for`. Verified by `test_relleno_de_goma.gd` (9 tests: 8 with 1 player offline, 1 with two riders) and `test_crossing_rescue.gd`, `test_crossing_solo.gd` unchanged.
- [x] 4. `inner_tube.tres`: description, `kept_overboard`.
- [ ] 5. Not done: the tube drawn on the swimmer's body; a HUD word for "flotando"; the life vest as a second row; reading the three roguelikes' sources once `reference/` is cloned.
