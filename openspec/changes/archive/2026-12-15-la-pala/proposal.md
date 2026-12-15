# Proposal: la-pala

## Why

The shovel-oar (`shovel_oar`) carries two capabilities: DIG and BURY_STASH. Its description promised "pa' cavar huecos de sombra, enterrar lo tuyo". DIG already had a reader, because the buried caches come up faster with it. Nothing read BURY_STASH, so:

- the shade pit was promised in two places and never existed: the item's own description, and `docs/BESTIARY.md`, where the heat dome's counter is "dig a shade pit". On a generated reef, the only shade is the limestone cave POI, when a reef rolls one. A player caught in the midday sun there has nowhere to take a siesta or cool off;
- "bury stashes" from `docs/ITEMS.md` and the requirement "Stashes" ("a buried bag is safe") had no way to bury anything;
- `TASKS.md` lists BURY_STASH under "Gear capabilities nothing reads yet" and in the todo-aparece follow-ups ("Then: the compass, charts and shovel-oar capabilities").

## What Changes

- **A pit, dug with the shovel-oar in hand.** It is a new ground recipe, `hueco` ("Hueco"). It needs the BURY_STASH capability and the shovel-oar in hand, and can go on beach, dune, scrub, hammock or casuarina ground (never rock or water). It takes an 8 s hold, 5 energy and one use of the shovel. The prompt reads "[E] Cavar Hueco": a ground recipe can now name its own verb (`RecipeData.ground_prompt_id`), and every other ground recipe still reads "Armar".
- **Shade from the sun, never a roof.** The pit's cell is shade on every peer (`GridTerrain.structure_shade`):
  - heat falls there as in any shade;
  - the sun's thirst factor stays off;
  - a siesta may be taken there;
  - a player standing in it is out of a patrol's sight, as under a roof.

  It keeps no rain off: a player in a pit gets soaked (`MeterContext.open_to_rain`). A fire's smoke still shows from it at night, and the squall's overlay is not dimmed there (`TerrainQuery.is_roofed`). The terrain view's own shade decals are untouched, because the pit draws itself.
- **Things buried at its bottom.**
  - With a stack in hand, a press buries the whole stack ("Enterrar: Coco"), up to the tuning's `pit_stacks` (4). A sealed bundle goes in whole.
  - With nothing in hand, a press digs out every stack that fits in the bags ("Sacar del hueco: Coco +1"). What does not fit stays buried.
  - Keepsakes and the secret's items never go in, the same rule as a bundle's.
  - Food keeps turning down there.
  - Nothing steals from the pit (thieves take pick-ups only), and a captive's confiscation never reaches it.
  - What is buried stays when the party sails.
- **Every peer sees it.** The pit, its shade and the ids of what is buried reach every client and a late joiner. Each client's prompt says what the host will do, and only the host buries or digs out.
- **Art.** A hand-drawn 16×16 pit with its dug heap, and the same pit with a cloth bundle at the bottom (`structures/hueco.png`).
- **The shovel's description** drops the hurricane dig-in, which waits on the storm.

## Capabilities

### Modified Capabilities
- `crafting-inventory`: new requirement "The shovel-oar's pit".
- `guardacostas-stealth`: "Hidden states" adds standing in a dug pit.
- `inventory-hud`: "Ground craft and feed prompts" lets a ground recipe name its own verb.

## Impact

- New: `game/scenes/structures/hueco.gd` and `hueco.tscn`, `game/resources/recipes/hueco.tres`, the art sheet, its frames and license rows.
- Changed:
  - `GridTerrain`: `structure_shade`, `shade_by_structure`, `is_roofed`.
  - `TerrainQuery.is_roofed`.
  - `MeterContext.open_to_rain`, which `PlayerBody` fills.
  - `SoakTuning.rate`.
  - The storm overlay, patrol smoke, the terrain view and the tide band now read roofs.
  - `GroundCraft.prompt_id_for`, `RecipeData.ground_prompt_id`, `CraftingTuning.pit_stacks`.
  - Three HUD prompt verbs.
- Tests: `test_la_pala.gd`, `test_la_pala_solo.gd` (1 player, offline, on the sandbar with the HUD), `test_la_pala_net.gd`.
- No new item, autoload or network message. Solo: one offline player digs, shelters and buries alone; nothing in the rule needs a teammate.
