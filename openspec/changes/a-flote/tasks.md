# Tasks: a-flote

## 1. Data

- [x] 1.1 `CrossingTuning.refloat_item`, `refloat_count`, `refloat_hold_s`, `refloat_integrity`; `crossing_tuning.tres` driftwood, 2, 4 s, 20.
- [x] 1.2 `CrossingText.broke_refloat` and `refloated` lines; `hud_text.tres` prompt verb and label `refloat`.

## 2. The float

- [x] 2.1 `VesselIntegrity.refloat` and `refloated`: once, never above the maximum, only a broken vessel with integrity.
- [x] 2.2 `RescuePoint.Kind.REFLOAT` at the deck: offered to a swimmer carrying the wood (`Crossing.can_refloat_by`).
- [x] 2.3 `Crossing.refloat_by` (host): takes the wood, floats the raft, raises the deck with its shade, clears the clinging riders.

## 3. Every peer

- [x] 3.1 Clients float a broken raft when the resync's value is above 0 (`_show_refloated`).
- [x] 3.2 `CrossingSnapshot.refloated`, read by joiners.
- [x] 3.3 `CrossingHud`: the break's line while the raft can float again, and the float's line.

## 4. Docs and tests

- [x] 4.1 `docs/GAME_DESIGN.md` §8.
- [x] 4.2 `test_a_flote.gd` (1 player) and `test_a_flote_net.gd` (host and client, joiner, solo sends nothing).
- [x] 4.3 Re-pin `test_crossing_squall.gd`: after a first break every climb and pull point is off, and the sunk deck is offered to nobody without wood.
- [x] 4.4 The crossing suites, the full suite and the four-player co-op check pass.
