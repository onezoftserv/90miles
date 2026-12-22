# Tasks

## 1. The rats

- [x] 1.1 `CreatureData.spared_item_ids`; `prowl_tiles` read by the night thief (D3, D4); verify: a tin is never taken, food 11 tiles off is left, a rat stays within 7.5 tiles of its nest
- [x] 1.2 The pot (D5): `CreatureHandle.holds_for`, `Creature.shoo`, `NightThief.shoo`; verify: no prompt with bare hands or a coconut, the prompt `trap_rat` with the caldero, the rat gone and its coconut in the pack
- [x] 1.3 `rata.tres`, its album, codex and hint, its apunte, `trap_rat` in `hud_text.tres` (D2, D7)
- [x] 1.4 The art: a hand-drawn sheet, its recipe and licence lines, `rata_frames.tres`, `creature_art.tres`; verify: `python3 -I -m unittest discover -s tools/art -p 'test_*.py'`
- [x] 1.5 The posts row (D1); verify: on shipwreck reefs at island 5, seeds 1–40, 3 or 4 rats within 4 tiles of the hull and every older rule's posts unchanged; none on the other chains
- [x] 1.6 The tests that pin the end of the posts table gain `rata`, each with a dated comment; verify: they pass

## 2. Tests

- [x] 2.1 `test_los_ratones.gd`: the data, the row, the posts over seeds, theft by day and night, the tin, the prowl, the light, the pot
- [x] 2.2 `test_los_ratones_solo.gd` (1 player, offline, through the shell): the rats by the hull, a coconut taken by day and by night with the tins left, bare hands trap nothing, the galley's caldero traps one
- [x] 2.3 `test_los_ratones_net.gd`: a client sees the rats, the taken coconut gone, and one rat fewer after the host traps one under the client's pot
- [x] 2.4 Import twice, smoke run, the touched suites; verify: clean

## 3. Bands and docs

- [x] 3.1 Bands (D8): heading the shipwreck reef, rats against `--posts-off=rata`, the same seeds: careful 17 → 17/20, four players 6 → 5/10; record in the design
- [x] 3.2 Docs: `docs/BESTIARY.md` row 31, `docs/ISLANDS.md` (the shipwreck reef's "Built as"), `TASKS.md`
- [x] 3.3 Final checks in CI: import twice, smoke, the full suite in three shards (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
