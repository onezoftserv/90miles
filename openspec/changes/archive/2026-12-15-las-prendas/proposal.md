# Proposal: las-prendas

## Why

Two wearables could be worn but did nothing a run reads, and one of them could not be found at all. `equipment` (#204) made gear work only worn and `cae-mal` made the oyster cut read worn gloves, but no island, trader or recipe gave gloves, so the dogtooth rock's oysters always cut. The sunglasses' only rule, `WeatherData.binoculars` GLARE ("in the glare you can still look through the binoculars"), had no reader and no weather used it, so the item promised something the game did not keep (harsh review: "passive modifiers and capabilities the run never reads"; `test_item_sources.gd` WAITS_ON).

## What Changes

- **Gloves from a rag.** A bench recipe `guantes`: one cloth, cut with a blade (8 s). Cloth is found on the sandbar and coast cay (caches, the stranded boat, the camp of the ones who left, Tito's stall), so the gloves are there before the dogtooth rock's oysters.
- **The calm's glare.** The scorching calm now glares (`binoculars = GLARE`): from 10:00 to 16:00 its sun on the water blinds the binoculars. A new condition `BINOCULARS_SEE` reads the weather's optics (CLEAR yes, BLOCKED no, GLARE outside the midday or with GLARE_PROTECTION worn). The binoculars swim asks it to be found and to start, after the clear sky and the binoculars in hand.
- **It says why.** A refused swim reads "Con esta resolana no se ve na'. Hacen falta espejuelos." / "Can't see a thing in this glare. You need sunglasses." (rutas-claras' refusal row, new key `route_glare`). The route's description says it too.
- **Sunglasses on Fefa's stall.** One pair a run, value 4.
- **test_item_sources reads the parajes.** The places that dress the islands lay loot (the dogtooth rock's oysters, the monte's wild tobacco); the test now counts it, so oysters and wild tobacco come off its waits-on list with gloves and sunglasses.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: ADDED "Cloth gloves are made at the bench".
- `escape-routes`: ADDED "The scorching calm's glare blinds the binoculars".

## Impact

- Data: `recipes/guantes.tres`; `weather/calm.tres` (`binoculars = 1`); `routes/binoculars_swim.tres` (the glare condition in requirements and discovery, the description); `npc_trader_fefa.tres` (`espejuelos`); `hud_text.tres` (`route_glare`).
- Code: `ConditionData.Kind.BINOCULARS_SEE` (appended); `ConditionCheck.binoculars_see`; `RouteRefusal.GLARE`.
- Tests: `test_las_prendas.gd`, `test_las_prendas_solo.gd` (1 player, offline, through the shell); re-pinned `test_craft_list.gd` (the gloves row), `test_los_prismaticos.gd` (the afternoon), `test_launch_spot_solo.gd` (14:00 wears sunglasses), `test_item_sources.gd` (parajes, waits-on list).

## Out of scope

- The sandals (the urchin field, `los-erizos`) and the military belt's slots (`el-cinto`): their own changes.
- The barracuda reading the sunglasses' SHINY tag in the water: `las-picuas` already reads SHINY.
