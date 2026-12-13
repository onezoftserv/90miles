# Tasks: todo-aparece

Built on 2026-12-12 in its own checkout on main fc5a384, from the harsh review's finding "30 of 106 items never appear" (the binoculars stay with the review thread's `los-prismaticos`).

## 1. The rule
- [x] 1.1 `test_item_sources.gd`: every item has a source the run runs or a `WAITS_ON` entry naming its change; every recipe makeable (bench recipes from the bench islands); every creature counter, route starter, feed and care item reachable; stale `WAITS_ON`, `BENCH_WAITS_ON` and `ROUTE_WAITS_ON` entries fail

## 2. Sources (data only)
- [x] 2.1 `buried_caches.tres`: `broken_bottle` (1.5) and `pliers` (0.75)
- [x] 2.2 `tide_tuning.tres`: `machete` in the chamber cache (0.75)
- [x] 2.3 `crossing_tuning.tres`: `hardwood` in the flotsam (0.5)
- [x] 2.4 Traders: Ramón's `hongo_playa`, Fefa's `mango`, Mirta's `bird_eggs`
- [x] 2.5 `hongo_playa`: a first use that turns a raw fish in the bag into `carnada_dormida` (6 s); eating falls through when there is no fish
- [x] 2.6 `recipes/spear.tres` and `recipes/snare.tres` at the bench
- [x] 2.7 `recipes/suero_casero.tres`: coconut and salt (the sea grape grows only where there is no bench); its description and the item's

## 3. Tests
- [x] 3.1 `test_todo_aparece_solo.gd` (1 player, offline, through the shell): cache bottle and rag to a chismosa; the spear and the snare at the sandbar's bench; Ramón's mushroom to bait on the reef
- [x] 3.2 Re-pinned with dated comments: `test_craft_list.gd` (the spear and the snare join the bench list), `test_animo_solo.gd` (eating the mushroom is its second use), `test_food_items.gd`, `test_recetas_de_oficio_solo.gd` and `_net.gd` (the suero takes salt)
- [x] 3.3 `test_run_bot.gd` keeps main's seed (39 since `parajes-del-arrecife`), which plays the same winning run on main and on this change, 6/6 in the file

## 4. Docs
- [x] 4.1 `docs/ITEMS.md` sources; `TASKS.md` entry

## 5. After
- [ ] 5.1 The items in `WAITS_ON` leave it as their changes ship (`equipment`, identification and cooking in `item-effects-runtime`, `los-prismaticos`' binoculars, the lighthouse chain's well). `agua-dulce`'s still cup left it when #195 merged: the scan reads the nailon at a reef's landing, so the solar still is made and gives the cup
- [ ] 5.2 The passive modifiers and capabilities nothing reads (lure, fins, pliers' build speed, the belt, hats, compass, charts, shovel, Mirta's other goods): the next change
