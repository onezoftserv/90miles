# Tasks

## 1. Data

- [x] 1.1 `SurvivalTuning.max_health` and `max_health = 100.0` in `survival_tuning.tres`.
- [x] 1.2 `PromesaTuning` and `promesa_tuning.tres` (piece, cost, Salud on getting up, floor, hold, offset, cues, lines).
- [x] 1.3 `hud_text.tres`: the prompt's verb and label (`make_promise`).

## 2. The rule

- [x] 2.1 `SurvivalMeters`: `health_max`, `promise`, `make_promise`, `can_promise`, kept at 0 Salud for a player alone and at the timer's end otherwise. Verified by `test_la_promesa.gd`.
- [x] 2.2 `player.tscn`: `health_max` and `promise` synced with the player. Verified by `test_la_promesa.gd` and `test_anima_net.gd` (the client's own peer, a late joiner, kept).

## 3. The place

- [x] 3.1 `PromisePoint`, `AnimoPlaces.can_promise` and the host's `_on_promise`. Verified by `test_la_promesa.gd` (1 player offline at the shrine; no point at the wrecked raft; each for themself).

## 4. HUD

- [x] 4.1 `PromiseMark` in the Salud bar and the two notice lines. Verified by `test_la_promesa.gd`.

## 5. After playing (owner)

- [ ] 5.1 Is 20 the right price and 15 enough to live on? Should the promise also be offered on the islands with no Virgencita?
- [ ] 5.2 The voice pass on the two lines and the prompt.
- [ ] 5.3 The full suite on the merged branch (run by the session that merges the parallel slices).
