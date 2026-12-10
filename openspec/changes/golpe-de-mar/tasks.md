# Tasks

Built on 2026-12-10 in the shared checkout (wave 3), without waiting for owner answers. The calls are in proposal.md.

## 1. Plan

- [x] 1.1 `CrossingBeat.Kind.SWELL` with a side; wire checks. Verified by `test_golpe_de_mar.gd`.
- [x] 1.2 `CrossingPlan._roll_extras` and `_open_slots`: swells by the tuning's chance, pacing kept, the crossing's draws untouched. Verified by `test_golpe_de_mar.gd` (60 seeds) and the unchanged `test_crossing_plan.gd`, `test_crossing_pacing.gd`, `test_crossing_balance.gd`.

## 2. Data

- [x] 2.1 `SwellTuning` and `resources/swell_tuning.tres` (numbers and four lines, es/en).
- [x] 2.2 `hud_text.tres`: verb "Agarrarse", label "a las amarras".

## 3. Crossing

- [x] 3.1 `CrossingSwell`, `BracePoint`: the call, the hold, the landing (shove, footing, integrity), tied riders, boards. Verified by `test_golpe_de_mar.gd` (1 player offline; two riders; boards).
- [x] 3.2 `CrossingSwellLook` and the HUD lines.
- [x] 3.3 Play state `"swell"`. Verified by `test_golpe_de_mar.gd` and `test_crossing_sea_changes_net.gd` (a client's hold counts on the host).

## 4. Bot and checks

- [x] 4.1 `tests/helpers/run_bot.gd`: the rider holds on (dated 2026-12-10). `test_run_bot.gd` run.
- [x] 4.2 Every `test_crossing_*.gd` file, `test_el_lanchero.gd`, the import and the smoke run.
- [ ] 4.3 The full suite on the merged branch (the lead).

## 5. After playing (owner)

- [ ] 5.1 Is 6 s enough to walk from the paddle; should the unbraced fall be a knock-down instead; more than one swell on the final crossing?
- [ ] 5.2 A sound for the call and the landing; hand-drawn crest art.
