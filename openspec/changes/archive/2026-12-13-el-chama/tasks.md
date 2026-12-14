# Tasks: el-chama

Built 2026-12-13 after `la-jutia` (caras-propias 5.1). The calls are recorded in design.md.

## 1. The boy's pose rules

- [x] 1.1 `tools/art/poses.py`: `WALK_BOBS`, the bob-aware shrink (`SHRINKS`, `shrink_walk`), the boy's crouch, lying and chest-lift rules, per-figure made cells (`FIGURES`, `made_cells(figure)`, `BODY_FIGURES`), `build_sheet` and `invariant_problems` by figure; verified by `tools/art/test_poses.py` (`BoyFigureTest`)
- [x] 1.2 `tests/helpers/pose_rules.gd`: the same rules and the shrink check (`shrink_problems`), `made_cells` and `invariant_problems` by figure; verified by `test_look_parts.gd`

## 2. The builder and the art

- [x] 2.1 `tools/art/companions.py`: the recipe's `figures` list built before the heads (`build_figure`: shrink, the figure's rules, the fix, the rim, the invariant), `build_part` over a body built in the same run, `--fixes`, and the refusals of design.md D6; verified by `tools/art/test_companions.py` (`FigureTest`)
- [x] 2.2 `tools/art/companions.json`: `body_boy` and `outfit_tee_shorts_boy`; `hair_yunior` over `body_boy`, 3 blank rows lower; `tools/art/fixes/body_boy.png` from `body_man`'s fix; built into `game/assets/art/characters/parts/` with their `.tres` (figure `boy`) and `.import`; verified by `python3 -I tools/art/companions.py` writing the tracked bytes twice (`test_companions.py`)
- [x] 2.3 Licence blocks in `parts/License.txt` (the two new sheets in the MetroCity block, the boy figure's own block, `hair_yunior`'s note); verified by `python3 -I tools/art/check.py game/assets/art/characters/parts` (0 problems)

## 3. The game

- [x] 3.1 `LookPart.figure` (`""` or `boy`, `FIGURES`) and its check in `problems()`; `LookComposer` lists a part on another figure than its body's in `ComposedLook.fallbacks`; verified by `test_el_chama.gd` and `test_look_parts.gd`
- [x] 3.2 `scenes/npc/looks/yunior.tres` wears `body_boy`, `outfit_tee_shorts_boy` and `hair_yunior`; verified by `test_el_chama.gd` and `test_caras_propias.gd`

## 4. Tests

- [x] 4.1 `test_el_chama.gd`: Yunior on the boy's figure with no fallback; head-top drops per pose family on the same feet; the portrait is the standing frame; mixed figures are reported; nobody else wears boy parts and the lobby offers none; a solo player, offline, meets him on the coast cay drawn on the boy's figure
- [x] 4.2 `test_look_parts.gd`: the shipped list (three bodies, four outfits), the grown bodies' shared mask, every part names its figure, the boy parts are the grown ones shrunk, three rows shorter on the same feet, the invariant tells the figures apart

## 5. Checks and docs

- [x] 5.1 `OPENSPEC_TELEMETRY=0 openspec validate el-chama`; import twice with no ERROR; smoke 0 problems
- [x] 5.2 The look, companion and art GUT files (`test_el_chama`, `test_look_parts`, `test_caras_propias`, `test_caras_conocidas`, `test_look_composer`, `test_head_anchor`, `test_la_pinta`, `test_art_tracked`, `test_player_art`, `test_body_look`, Yunior's and his errands' tests, `test_first_voices`) pass: 40 files, 297 of 297; `python3 -I -m pytest -q tools/art` 345 passed
- [x] 5.3 `docs/CHARACTERS.md` (Yunior drawn as a boy), `TASKS.md` (the `el-chama` entry, the `yunior` entry's note), `caras-propias` 5.1 ticked
