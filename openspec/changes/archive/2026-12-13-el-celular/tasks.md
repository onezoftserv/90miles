# Tasks: el-celular

Built 2026-12-13 after `el-chama`. The calls are recorded in design.md.

## 1. The icons

- [x] 1.1 Hand sources `tools/art/fixes/structures/estampa_celular.png` and `estampa_celular_cargado.png` (master palette), two `structure_sheets.json` entries, built into `game/assets/art/endings/` with their `.import`; verified by `python3 -I -m pytest -q tools/art/test_structures.py` (the tracked recipe names only tracked hand sources) and `python3 -I tools/art/check.py game/assets/art/endings` (0 problems)
- [x] 1.2 Licence lines in `game/assets/art/endings/License.txt` and `tools/art/fixes/structures/License.txt`; verified by the same check

## 2. The chair

- [x] 2.1 `npcs/yunior.tres`: `Role_chair` names `celular.png`, `Role_chair_charged` names `celular_cargado.png`; verified by `test_el_celular.gd`
- [x] 2.2 `EndingPicture.chair_icon_of` reads the run's flags (`EndingScene.holds`) and `losses` passes `summary.flags`; verified by `test_el_celular.gd` and `test_las_estampas.gd`

## 3. Tests

- [x] 3.1 `test_el_celular.gd`: the two roles' icons (16×16, black edges, apart); dead until the errand is done, for every lost fate, none when arrived or in another ending; a gated role leaves a bare chair; a solo player landed with Papo sees the chair hold the phone the line names, both ways

## 4. Checks and docs

- [x] 4.1 `OPENSPEC_TELEMETRY=0 openspec validate el-celular`; import twice with no ERROR
- [x] 4.2 `test_el_celular`, `test_las_estampas*`, `test_los_finales*`, `test_yunior`, `test_los_encargos*`, `test_suite_integrity` pass
- [x] 4.3 `docs/CHARACTERS.md` (the drawn chair), `TASKS.md` (the `el-celular` entry)
