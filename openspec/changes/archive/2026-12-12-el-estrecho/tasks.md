# Tasks

Built 2026-12-12 after `el-guardacostas`, with the calls made in design.md (no owner answers).

## 1. The Strait

- [x] 1.1 `EstrechoTuning` and `estrecho_tuning.tres`; `EstrechoPass` (the last stretch, the squall, the sharks, the cutter's last pass via `CutterPass.placed(..., wanted_s)`); `Crossing.launch` applies it on the final crossing. Verified by `test_el_estrecho.gd`.
- [x] 1.2 The Gulf Stream for every vessel on the final crossing (`EstrechoPass.strait_route`, `Crossing.enter_strait`, on every peer from the island keeper). Verified by `test_el_estrecho.gd`.
- [x] 1.3 The opening line on the HUD; the cutter's coast warning is not said on the final crossing. Verified by `test_el_estrecho.gd`.

## 2. Devuelto

- [x] 2.1 `IslandTravel.caught_on_final` feeds the router; `CaptureScene.end_devuelto` (RPC) and `devuelto_reached`; `IslandTravel.end_devuelto` ends the run. It counts as a capture toward the Pluma. Verified by `test_el_estrecho_solo.gd` and `test_el_estrecho_net.gd`.

## 3. The ending

- [x] 3.1 `EndingScene` (pick, pages, fill); `ending_solo.tres`, `ending_los_que_llegamos.tres`, `ending_devuelto.tres`; `RunSummary.ending_id` and `ending_pages`; the card opens on the scene, and the heading reads "Devuelto". Verified by `test_el_estrecho.gd` and `test_el_estrecho_solo.gd`.

## 4. The run bot

- [x] 4.1 Nothing new to learn. `test_run_bot` on seed 20 still wins through the Strait (2,238 game s, 30 s more than before).

## 5. After playing

- [ ] 5.1 *Todos* and *El Niño* scenes and the flag-gated epilogue lines, once companions and Yunior exist.
- [ ] 5.2 A beach or pier behind the card, credits, and the owner's voice pass on the scenes.
- [x] 5.3 Measured on 2026-12-12 with the run-bot table, careful solo (`attentive --sight=11`), seeds 1 to 30, on main 87e83f47 and on the leftover-routes queue: 25 of 30 runs reach the Strait, 3 of them (12%) lose the raft there, and 2 of those drown. A median Strait crossing takes 47 of the raft. The queue changes nothing measurable (23 of 30 wins on both). A harder final gate belongs with the late-game tuning work. Notes: project file `leftover-routes-art/strait-measure-2026-12-12.md`.
