# Tasks: cabos-sueltos

## 1. The other four recipes

- [x] 1.1 Four page items (`receta_suero`, `cuaderno_maestra`, `cancionero`, `manual_reservista`) with READ uses that teach `suero_casero`, `agua_de_sereno`, `maracas`, `pala_de_campana`; hand-drawn icons in `tools/art/fixes/items/`, built to `game/assets/art/items/`, licence blocks, `item_icons.json` (126 -> 130).
- [x] 1.2 Four rows in `found_pages.tres` beside the reef's guaranteed points, from islands 4, 4, 4 and 5; second rows by the storm key's points and the blue-hole reef's palm grove.
- [x] 1.3 `test_cabos_sueltos_solo.gd` (1 player, offline): each page teaches a Pescador its recipe, says so and stays; a solo run lays each page once, beside its point, no earlier than its island.

## 2. The fittings lines

- [x] 2.1 `InteractPrompt.raft_fittings_lines` (whole names, two lines, "+N"); the launch prompt and the raft's list use it; `raft_fitting_more` in `hud_text.tres`.
- [x] 2.2 `test_raft_list.gd` (1 player, offline): four fittings wrap whole; nine take two lines and end on "+4", in the prompt and the list's head.

## 3. Rows stay put

- [x] 3.1 `CraftList` leaves room for the longest listed recipe's detail lines.
- [x] 3.2 `test_craft_list.gd` (1 player, offline): pointing at each row on show moves no row; the long recipe's five lines all show. Re-pinned the sandbar's list (nine rows) and the raft list's row lookup (by list index).

## 4. Close

- [x] 4.1 Import twice, smoke run, GUT.
- [x] 4.2 `TASKS.md` and `recetas-de-oficio`'s open task.
- [x] 4.3 CI green on the PR. (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
