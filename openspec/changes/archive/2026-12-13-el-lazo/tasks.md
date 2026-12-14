# Tasks: el-lazo

## 1. Data

- [x] 1.1 `FoodTuning` group "Traps overnight": `trap_terrain`, `trap_set_hold_s`, `trap_min_night_s`, `trap_scan_s`, `trap_reach_tiles`, `trap_chance`, `trap_take_hold_s`, `trap_wear`; values in `food_tuning.tres`.
- [x] 1.2 `practica_tuning.tres`: `trap_catches` gains `crab_raw`.
- [x] 1.3 `hud_text.tres` prompt verb `trap_set` ("Armar trampa con" / "Set a trap with"); the target is the item's name.

## 2. The trap

- [x] 2.1 `HandWork.Verb.SET`: `verb_for` (after the net's throw and cast), `hold_time_for`, prompt and target; host work lays the held item as a pick-up with its uses and hands it to the keeper.
- [x] 2.2 `TrapKeeper` (child of the session on the host): set traps, the night count, the visits a second, the dawn's roll, the catch laid with its hold, the wear; drops traps whose pick-up is gone.

## 3. Tests and checks

- [x] 3.1 `test_el_lazo.gd` (exactly 1 player, offline, on a real reef): the data; setting (uses kept, taken back, not in water, not any tool, the net's order); the dawn (a visit and the dice, no visit, a short night, the last use, a visit too far, the setter's luck); practice on taking the catch.
- [x] 3.2 `test_el_lazo_net.gd`: a client's set done by the host lays the trap on the client too; the dawn's catch reaches the client; a client's own call does nothing.
- [x] 3.3 `openspec validate el-lazo`; import twice with no ERROR; smoke 0 problems; related suites (27 files, 196 tests: el inglés, HUD text, enredado, la nasa, la pesquera, la práctica, tool verbs, gear items, equipment, interact prompt, world item, pesca de arrastre, item sources, food net, suite integrity); enredado's two "dry sand does nothing" checks now expect the set (2026-12-13). No bot bands: the bot never holds a trap (design D7).
- [x] 3.4 Docs: ITEMS.md (snare, net), TASKS.md (`fishing-traps` done).
