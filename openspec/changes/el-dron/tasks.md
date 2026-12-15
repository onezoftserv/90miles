# Tasks: el-dron

## 1. Data and generic pieces

- [ ] 1.1 `SetPieceSites.fits(piece, chain)` (D2; content-data "A set piece's place filters"); verify: unit tests on the drone's piece and a families-or-ids piece
- [ ] 1.2 `set_pieces/the_drone.tres`, `DroneTuning` and `drone_tuning.tres`; `estrecho_tuning.tres` gains `pescador_dron`; HUD text: the prompt `wave_drone`, the lines `drone_came` and `drone_gone`, the flag line (D1, D5, D6, D7); the content check's drone reports (D12); verify: unit tests of the data and the checks

## 2. The drone

- [ ] 2.1 `DroneFlight` (the path: in, the circle, out; the point under the drone at any second; over) (D4); verify: unit tests of the path's distances and duration
- [ ] 2.2 `DroneKeeper`: furnished by the island when the piece fits and its roll holds; the moment on its dice; the host's pass (whom, heading, turn); `receive_pass`, `receive_seen`, `receive_pass_state` on a join; the lines (D3, D4, D7, D10); verify: unit tests of the furnish, the moment and the pick
- [ ] 2.3 `DroneWave`: one wave point per player, following its body; `usable_by` (own player, flying, no wave seen, out in the open, in sight); the host decides a completed hold, sets the flag, the drone blinks (D5, D6); verify: unit tests of each rule and of the flag set once
- [ ] 2.4 `DroneView`: the sprite and its shadow, the light on a sky layer, the blink and dip; the buzz by distance and side (D8, D9); the hand-drawn sprite and the `drone_buzz` loop (recipe, bank, mix tier, licences); verify: the art and audio tool tests, a unit test of the buzz levels

## 3. Tests, bot and docs

- [ ] 3.1 `test_el_dron.gd`, `test_el_dron_solo.gd` (1 player, offline, through the shell on the storm key: the pass, a wave in the open, no wave under a roof, the Strait with him), `test_el_dron_net.gd` (a client's wave, a joiner during a pass); verify: all pass
- [ ] 3.2 The run bot reports the drone's passes; paired runs with the drone pinned on and off (D11); record the numbers in the design
- [ ] 3.3 Docs: `docs/ISLANDS.md` (set piece 9), `docs/CHARACTERS.md` (the fisherman), `docs/CONTENT_MANIFEST.md`, `TASKS.md`
- [ ] 3.4 Final checks: import twice clean, smoke 0 problems, the art and audio tool tests, `openspec validate el-dron`, the affected suites; the full suite in CI's three shards
