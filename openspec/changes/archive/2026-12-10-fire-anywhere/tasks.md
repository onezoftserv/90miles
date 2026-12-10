# Tasks

Built on 2026-12-08 on `claude/project-thread-3u4dwd` without waiting for owner answers (owner, 2026-12-08). The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `RecipeData.ground_craft`, `ground_energy`, `burn_s`; `recipes/small_fire.tres` (Fogatica). Verified by `test_data_classes.gd`, `test_content_validator.gd`, `test_fire_anywhere_solo.gd`.
- [x] 1.2 `CraftingTuning.fire_low_s`, `fire_feed_item_id`, `fire_feed_s`, `fire_feed_hold_s` and their values in `crafting_tuning.tres`.
- [x] 1.3 `reef_traps.tres`: 2 dry grass in the scrub. Re-pinned: `test_reef_traps_data.gd` (three ambient entries), the two recorded island hashes (`test_island_zones.gd`, `test_island_layout_writer.gd`).
- [x] 1.4 `hud_text.tres`: the verbs "Armar" and "Echarle leña a", the label "la candela". Verified by `test_hud_text.gd`.

## 2. Making it

- [x] 2.1 `GroundCraft`, `Crafter.ground_recipe` and `make_on_ground`, `SitePlacer.grounds`, `ground_fits` and the structure payload. Verified by `test_fire_anywhere_solo.gd` (made on a generated reef from what lies there; the lighter; water, the raft's site, missing inputs, downed; walking off; a pick-up first; the bench first).
- [x] 2.2 `small_fire.tscn`.

## 3. The fire

- [x] 3.1 `Fire`: the recipe's burn time, no embers for a ground fire, `low`, `feed`, `FireFeed`, the squall. Verified by `test_fire_anywhere_solo.gd` (150 s and gone, feeding, the squall, the night drain) and the existing fire tests unchanged (`test_fire.gd`, `test_structure_sync.gd`, `test_structure_sync_net.gd`, `test_coast_cay_bench.gd`).
- [x] 3.2 The raid on a generated reef: no crab in its light while it burns, bites and theft once it dies, and a fire lit at the warning outlasts the raid. Verified by `test_fire_anywhere_solo.gd`.
- [x] 3.3 Host and client: the client's prompt, the fire on the client, low, fed, gone; a client's own change reaches no one. Verified by `test_fire_anywhere_net.gd`.

## 4. Documents

- [x] 4.1 `docs/GAME_DESIGN.md` §6, `docs/BESTIARY.md` "La cangrejera", `TASKS.md` Milestone C.
- [ ] 4.2 The full suite on the merged branch (run by the session that merges the parallel slices).

## 5. After playing (owner)

- [ ] 5.1 Play two nights on a reef solo: is 150 s right, is 60 s of "low" enough warning, does the fogatica make the bench fire pointless?
- [ ] 5.2 Clone `reference/` and check how SPD, Brogue CE and DCSS treat light and fuel; record it in design.md.
- [ ] 5.3 Decide: a low-fire look or sound (today only the prompt says it), cooking at a fire, a patrol on a reef so the fire is a trade there too.
