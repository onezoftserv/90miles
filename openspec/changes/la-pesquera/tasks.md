# Tasks: la-pesquera

## 1. Data

- [x] 1.1 `FoodTuning` group "Spear and line": `spear_terrain`, `spear_hold_s`, `spear_energy`, `spear_chance`, `line_reach_tiles`, `line_hold_s`, `line_chance`; values in `food_tuning.tres`.
- [x] 1.2 `hud_text.tres` prompt verbs and labels `spear_fish` ("Pescar con" / "la lanza"), `line_fish` ("Echar" / "el cordel al agua").

## 2. The verbs

- [x] 2.1 `HandWork.Verb.SPEAR` and `LINE`: `verb_for` (after the net's verbs), `hold_time_for` (Pesca level; the lure's rate on the line), prompts.
- [x] 2.2 Host work: the spear's energy, use and dice; the line's dice and use on a catch; practice on a catch.

## 3. Tests and checks

- [x] 3.1 `test_la_pesquera.gd` (exactly 1 player, offline, on a real reef): the data; the spear in the shallows (catch, miss, dry sand, hold time); the line at the water's edge (catch, no bite, inland, the lure's half wait); a full bag; practice; nothing else in reach first.
- [x] 3.2 `test_la_pesquera_net.gd`: a client's spear strike done by the host lands the fish in the client's bag on the client; a client's own call does nothing.
- [x] 3.3 `openspec validate la-pesquera`; import twice with no ERROR; smoke 0 problems; related suites (enredado, pesca de arrastre, la práctica, equipment, tool verbs); run bot bands. Done 2026-12-13 on main 8283c731 with `la-herida`, `el-lazo` and `el-mapa`: valid, import clean, smoke 0, 25 files (168 tests) pass, `test_run_bot` 6 of 6. Bands not re-measured: the run bot never strikes with a spear or casts a line, so none of its runs changes.
- [x] 3.4 Docs: ITEMS.md (spear, line, lure), TASKS.md (`fishing-traps`: the fishing half done, the traps to `el-lazo`).
