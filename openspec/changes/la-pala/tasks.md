# Tasks: la-pala

Built on 2026-12-12 in its own checkout on top of `a-la-brasa`, from the todo-aparece follow-up "Then: the compass, charts and shovel-oar capabilities". Nothing read BURY_STASH, and the shade pit promised by the shovel's description and the heat dome's counter did not exist.

## 1. The pit
- [x] 1.1 `Hueco` (`game/scenes/structures/hueco.gd`, `hueco.tscn`): `point_prompt`/`point_hold`/`prompt_target` for its `FoodPoint`, `bury`, `dig_out`, `advance`, the synced `buried` ids, drawing
- [x] 1.2 The recipe `hueco.tres`: ground craft, BURY_STASH, the shovel-oar in hand, sand and soil, 8 s, 5 energy
- [x] 1.3 `RecipeData.ground_prompt_id` and `GroundCraft.prompt_id_for`; the HUD verbs `dig_pit` "Cavar" / "Dig", `pit_put` "Enterrar:" / "Bury:", `pit_take` "Sacar del hueco:" / "Dig out:"
- [x] 1.4 `CraftingTuning.pit_stacks` (4)
- [x] 1.5 The shovel-oar's description drops the hurricane

## 2. Shade, not a roof
- [x] 2.1 `GridTerrain.structure_shade` and `shade_by_structure` (counted per cell), `is_shaded` with it, `is_roofed` without it; `TerrainQuery.is_roofed`
- [x] 2.2 `MeterContext.open_to_rain`, filled by `PlayerBody`; `SoakTuning.rate` soaks in a pit
- [x] 2.3 The storm overlay's shelter, the patrol's smoke, the terrain view's shade decals and the tide band's cave read roofs

## 3. Art
- [x] 3.1 Hand sheet `tools/art/fixes/structures/hueco.png` (the open pit with its heap, and with a bundle at the bottom), its `structure_sheets.json` entry, the built `structures/hueco.png`, `hueco_frames.tres`, both `License.txt` rows and `docs/ASSETS.md`

## 4. Tests
- [x] 4.1 `test_la_pala.gd`: the recipe offered only with the shovel in hand on sand, a use and energy spent, the cell shaded until the pit goes with the view's shade untouched, shade but no roof (the rain soaks, the smoke shows, a roof stops both), a stack back as it went in with its freshness, four stacks at most and never a keepsake, what does not fit stays, a sealed bundle whole
- [x] 4.2 `test_la_pala_solo.gd` (1 player, offline, on the sandbar with the HUD): "Cavar Hueco" and the 8 s hold; at midday heat rises beside the pit and falls in it, a siesta refused beside and allowed in it, hidden in it and not beside; coconuts buried and dug out through the prompts
- [x] 4.3 `test_la_pala_net.gd`: the pit and its shade on a client, a client's press buries on the host and digs out into its own bags, a late joiner sees the buried ids and the shade, the shade goes with the pit on every peer

## 5. Docs and checks
- [x] 5.1 `docs/ITEMS.md` (the shovel-oar's row and the pit), `TASKS.md` (this change; BURY_STASH read)
- [x] 5.2 Import clean, smoke 0 problems, the art builder's tests, the touched tests and the shade, rain, rest, stealth, smoke, terrain view, ground craft and HUD tests (81 files)

## 6. Follow-ups
- [ ] 6.1 Digging in for the hurricane with the shovel, once the storm has its change
- [ ] 6.2 The run bot digs a pit at midday on a reef with no shade, once it plans around heat
