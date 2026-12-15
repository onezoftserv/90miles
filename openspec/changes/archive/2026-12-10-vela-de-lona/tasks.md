# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `ModifierData.Stat.VESSEL_CROSSING_PACE`; `recipes/raft_vela.tres`; `sail_tuning.tres` and `SailTuning`; the prompt verbs and labels `furl_sail`, `unfurl_sail` in `hud_text.tres`.

## 2. At sea

- [x] 2.1 `CrossingSail`, `SailPoint`, `VesselFittings.with_stat`, and the crossing's hooks (pace on host and client, the squall's hit, the play state). Verified by `test_vela_de_lona.gd` (60 s in 48; no sail, no points; the squall's window; the rip, the lost fitting and the 10; solo from the seat in 4 s and not 3.9; set again at the mast; two riders; a swimmer; what a client accepts) and the existing crossing tests unchanged.
- [x] 2.2 Re-pinned `test_raft_chip.gd` and `test_raft_list.gd`: pips and rows are found by fitting id and name, because the raft's list grew.
- [x] 2.3 A host-and-client test of the sail (the state rides the play state every other part of the crossing uses; not yet tested with a real second peer). Done: `test_vela_de_lona_net.gd` over ENet (2026-12-15).

## 3. After playing (owner)

- [ ] 3.1 Is 1.25 worth a tarp, and is 4 s alone fair at the squall's 60 s warning?
- [ ] 3.2 A sail line in the squall forecast, a sound for the rip, and the sail on the beached raft's look.
- [ ] 3.3 The fittings line with more than three fittings.
