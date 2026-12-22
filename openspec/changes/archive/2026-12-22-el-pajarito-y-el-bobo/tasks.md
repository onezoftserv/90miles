## 1. Data and art
- [x] 1.1 `pajarito.tres` (CROSSING, MID and FAR, DAWN, 10%, a NOISE counter that answers FLEE) and `pajaro_bobo.tres` (CROSSING, MID, FAR and FINAL, 15%, a squall CONDITION_HOLDS counter), each +5 Ánimo once a day when seen
- [x] 1.2 Hand sources in `tools/art/fixes/creatures/`, `creature_sheets.json` entries, sheets built by `creatures.py`, `<id>_frames.tres`, `.import` files, licence blocks, `creature_art.tres` entries
- [x] 1.3 A journal note each in `apuntes.tres`

## 2. The noise flight
- [x] 2.1 `ambient.gd`: a NOISE counter that answers FLEE or REMOVE listens to the session's noise bus, and a noise that reaches the creature sends it off

## 3. Tests
- [x] 3.1 `test_el_pajarito_y_el_bobo_solo.gd` (1 player, offline): both load with art and a crossing rule off the coast; the roll by band and phase; both settle and each lifts Ánimo once that day; a noise on the raft sends the songbird off and not the booby; a noise that falls short is not heard; the squall sends the booby off and touches nothing
- [x] 3.2 `test_creatures.py` lists the two new sheets
- [x] 3.3 GUT runs of the new suite, `test_ambient.gd` and the creature, crossing and art suites on Godot 4.7.2

## 4. Docs
- [x] 4.1 `docs/BESTIARY.md` rows 37 and 38 marked built; `docs/CONTENT_MANIFEST.md` and `TASKS.md` content-batch-12 updated
