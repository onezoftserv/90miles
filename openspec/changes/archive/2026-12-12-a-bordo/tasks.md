# Tasks

Built 2026-12-12 after `papo`, `dayana`, `el-chino` and `el-guardacostas`. The calls are recorded in design.md, with no owner answers.

## 1. Companions aboard

- [x] 1.1 `NpcLookData.pose_frame_of(id, animation)`: a composed look's frame 0 of any animation, recoloured and cached (`frame()` takes the animation). Verified by `test_a_bordo.gd`.
- [x] 1.2 `CompanionKeeper.aboard_with(peers)`: the companions aboard a crossing with those riders, on every peer, from the record the host sends. Verified by `test_a_bordo_net.gd`.
- [x] 1.3 `CrossingCompanionsLook` (`Companions` under every crossing): seated in `crouch_down` on an intact shared deck in four seats clear of the riders, swimming in `swim_down` beside the riders on a swimmers' route, a board route or a broken deck (water-line shader, 1 px bob), nothing once the crossing ends. Verified by `test_a_bordo.gd` (deck, three seats, broken, swim routes, ended), `test_a_bordo_solo.gd` and `test_a_bordo_net.gd` (host and client in the same seat).
- [x] 1.4 The meters wait at sea (D5), checked by `test_a_bordo_solo.gd`.

## 2. The launch names who stays

- [x] 2.1 `CompanionKeeper.staying` and `staying_names`: the boarding rule on every peer, from the synced bodies. Verified by `test_a_bordo_solo.gd` and `test_a_bordo_net.gd`.
- [x] 2.2 `InteractPrompt.companion_lines` and `stay_line` on a raft's launch prompt and a ready carrier's prompt, with `companion_stays`, `companions_stay` and `companions_stay_count` in `hud_text.tres` (Spanish then English, ≤ 29 glyphs). Verified by `test_a_bordo.gd` (the forms and their length) and `test_a_bordo_solo.gd` (the HUD's own prompt over the wreck says "Papo se queda", and says nothing with him beside it).

## 3. The cutter's sprite

- [x] 3.1 `tools/art/fixes/creatures/cutter.png` (4 frames of 96x48) and the `cutter` entry in `creature_sheets.json`, built by `creatures.py` into `game/assets/art/creatures/cutter.png`. Licence lines in both `License.txt` files, the row in `docs/ASSETS.md`, and the id list in `tools/art/test_creatures.py`. Verified by `python3 -m pytest -q tools/art` and `python3 -I tools/art/check.py game/assets/art/creatures`.
- [x] 3.2 `cutter_frames.tres` and `GuardacostasArt.cutter_frames`, `cutter_cell`, `cutter_lamp_px`, `cutter_water_row` and `cutter_lamp(mirrored)`. Verified by `test_a_bordo.gd` (it loads, within the frame and rate budgets, the lens lit and dark).
- [x] 3.3 `CrossingCutterLook`: the hull is a `Sprite2D` from the sheet (mirrored on the east side, water line), its frame picked by `animation_for` / `frame_index`; the beam is still drawn in code from the lens pixel. Verified by `test_a_bordo.gd` and `test_el_guardacostas.gd`.

## 4. Checks

- [x] 4.1 `godot --headless --path game --import` twice with no error, and the smoke run with 0 problems.
- [x] 4.2 Every test file about companions, crossings, the cutter, the launch, prompts and art run one at a time. The results are in the change's report.
- [x] 4.3 A contact sheet of the cutter's frames and the companions' seated and swimming frames, at x4, in `/mnt/project-files/art-pass/`.

## 5. Follow-ups (not built)

- [ ] 5.1 A badge or small mark for companions at sea, if playtests miss it.
- [x] 5.2 The cutter's engine and loudhailer sounds (el-guardacostas 4.4; built by `el-megafono`, 2026-12-12).
