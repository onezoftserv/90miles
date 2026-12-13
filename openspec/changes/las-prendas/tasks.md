# Tasks: las-prendas

## 1. Gloves

- [x] 1.1 `recipes/guantes.tres`: cloth ×1, CRAFT_BLADE, 8 s, output `gloves` (design.md D1).
- [x] 1.2 `test_item_sources.gd` reads the parajes' loot (D6); gloves, oysters, wild tobacco and sunglasses come off WAITS_ON.

## 2. Sunglasses and the glare

- [x] 2.1 `ConditionData.Kind.BINOCULARS_SEE` (appended) and `ConditionCheck.binoculars_see` (D3).
- [x] 2.2 `calm.tres` glares; `binoculars_swim.tres` asks the glare condition to be found and to start, after the binoculars in hand; its description says so (D2).
- [x] 2.3 `RouteRefusal.GLARE` and `hud_text.tres` `route_glare` in both languages (D4).
- [x] 2.4 Fefa's `espejuelos` offer: one pair (D5).

## 3. Tests

- [x] 3.1 `test_las_prendas.gd`: only the calm glares; the glare blinds bare eyes at midday only; sunglasses work only worn; the swim's condition order; the refusal in both languages; the gloves recipe; Fefa's pair.
- [x] 3.2 `test_las_prendas_solo.gd`: exactly 1 player, offline, through the shell: gloves cut at the sandbar's bench, worn, an oyster pulled without bleeding; the calm at 14:00 refuses the swim with the glare line, and with sunglasses on the swim starts.
- [x] 3.3 Re-pinned: `test_craft_list.gd`, `test_los_prismaticos.gd`, `test_launch_spot_solo.gd`.
- [x] 3.4 Every test file that names the binoculars, routes' refusals, recipes, Fefa, the calm, gloves or sunglasses and `test_run_bot`, split over four processes: all passing (2026-12-13).
