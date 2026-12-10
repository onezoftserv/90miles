# Tasks

## 1. Data

- [x] 1.1 `RecipeData.taught_only`; `recipes/raft_amarre.tres` (a mend, so it works on a reef). Verified by `test_el_manual.gd` (no background, no fresh player, not on the bench's list), `test_data_classes.gd`, `test_content_validator.gd`, `test_craft_list.gd`.
- [x] 1.2 `ManualTuning`, `game/resources/manual_tuning.tres`.
- [x] 1.3 `hud_text.tres`: the page's and the stand's verbs and labels, "Presta: %s (%d usos)".

## 2. The manual

- [x] 2.1 `ManualPuzzle` (`island_for`, `spots`, state, messages), `ManualPage`, `ManualStand`; furnished by `SandbarIsland.furnish` (one added line). Verified by `test_el_manual.gd` (one island a run, never the secret cay, spots apart on dry land, one player solves it and learns) and `test_el_manual_net.gd` (client, joiner, the whole party learns, a client cannot find a page by saying so).

## 3. Te tiro un cabo

- [x] 3.1 `Oficio.lend`, `spend`, `uses_left`, `state_list`, `uses_mark`; `take_state` reads loans; `learn` over a loan. `EffectApplier` and `EffectLine` read param `lend`; `Raft.open_job_for` and `Crafter._finish` spend; the crafting list shows the makes left (one changed line). Verified by `test_el_manual.gd` and `test_el_manual_net.gd`, and the existing `test_recetas_de_oficio*.gd` unchanged.
- [x] 3.2 Tito's favour row. Verified by `test_el_manual.gd`, `test_trade.gd`.

## 4. Documents

- [x] 4.1 Spec deltas: `crafting-inventory`, `island-generation`, `npcs-dialogue`.
- [ ] 4.2 Read the three roguelikes once `reference/` is cloned and name files and functions in design.md.
- [x] 4.3 `docs/ITEMS.md` (the lashing and Tito's loan). `TASKS.md` lines are reported to the lead.
