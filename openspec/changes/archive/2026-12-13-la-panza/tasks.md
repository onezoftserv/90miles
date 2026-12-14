# Tasks: la-panza

Built 2026-12-13 after `el-celular` (caras-propias 5.2). The calls are recorded in design.md.

## 1. The panza figure's rules

- [x] 1.1 `tools/art/poses.py`: `PANZA`, the panza crouch (`CROUCH_PANZA`, `PANZA_CROUCH_DELETED_ROWS`), `FIGURES["panza"]` with the grown lying and chest-lift rules, `BODY_FIGURES["body_woman_panza"]`, `bump_walk` with the `around` and `over` modes (`BUMP_MODES`); verified by `tools/art/test_poses.py` (`PanzaFigureTest`)
- [x] 1.2 `tests/helpers/pose_rules.gd`: the same crouch, `made_cells` for `panza`, `bump_of` (reads the recipe), `bump_problems`, `same_pixel`; verified by `test_look_parts.gd`

## 2. The builder and the art

- [x] 2.1 `tools/art/companions.py`: a `figures` entry's `bump` (`_bumps`), `build_figure` lays it for the panza figure with the grown body from the recipe (`sources`), and the refusals of design.md D6; verified by `tools/art/test_companions.py` (`FigureTest`, `PanzaFigureTest`)
- [x] 2.2 `tools/art/companions.json`: `body_woman_panza` (the belly in profile) and `outfit_tee_shorts_panza` (the belly in profile, the hem from the front); `hair_marisol` over `body_woman_panza`; `tools/art/fixes/body_woman_panza.png` from `body_woman`'s fix; built into `game/assets/art/characters/parts/` with their `.tres` (figure `panza`) and `.import`; verified by `python3 -I tools/art/companions.py` writing the tracked bytes twice (`test_companions.py`)
- [x] 2.3 Licence blocks in `parts/License.txt` (the two new sheets in the MetroCity block, the panza figure's own block, `hair_marisol`'s note) and `tools/art/fixes/License.txt`; verified by `python3 -I tools/art/check.py game/assets/art/characters/parts` (0 problems)

## 3. The game

- [x] 3.1 `LookPart.PANZA` in `LookPart.FIGURES`; `hair_marisol.tres` names the panza figure; verified by `test_la_panza.gd` and `test_look_parts.gd`
- [x] 3.2 `scenes/npc/looks/marisol.tres` wears `body_woman_panza`, `outfit_tee_shorts_panza` and `hair_marisol`; verified by `test_la_panza.gd`, `test_marisol.gd` and `test_caras_propias.gd`

## 4. Tests

- [x] 4.1 `test_la_panza.gd`: Marisol on the panza figure with no fallback; in profile the belly is never behind a grown woman, 2 px out at rest and further on every step; a swung arm keeps its pixels on the body and the shirt; seated, the belly rests on her lap; from the front the hem dips, and from behind nothing changes; mixed figures are reported; nobody else wears panza parts and the lobby offers none; a solo player, offline, meets her on the sandbar with her belly
- [x] 4.2 `test_look_parts.gd`: the shipped list (four bodies, five outfits), every part names its figure, the panza parts are the grown ones with the recipe's belly, the belly stands 2 px out at rest on the same head and feet, the invariant tells the figures apart

## 5. Checks and docs

- [x] 5.1 `OPENSPEC_TELEMETRY=0 openspec validate la-panza`; import twice with no ERROR; smoke 0 problems
- [x] 5.2 The look, companion and art GUT files (49 files, every test file that reads looks, parts, pose rules or Marisol, with `test_suite_integrity`) pass: 371 of 371; `python3 -I -m pytest -q tools/art` and CI's `unittest discover` 364 passed
- [x] 5.3 `docs/CHARACTERS.md` (Marisol drawn pregnant), `TASKS.md` (the `la-panza` entry), `caras-propias` 5.2 ticked
