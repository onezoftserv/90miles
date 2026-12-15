# Tasks: el-hotel

## 1. The variant layer

- [x] 1.1 `ChainVariantData`: `poi_ids`, `routes`, `route_count`, reference fields, `changes_generation()` true for any of them (D1); verify: a unit test reads them from a variant built in code
- [x] 1.2 `ChainVariants.generating`: the copy gains the POIs (required, no duplicates, `poi_count` raised), the route rows and the route count (D2); verify: a unit test generates a chain with a test variant that adds a POI and a route and finds both, and seeds 1–40 of every shipped chain keep their text and island hash
- [x] 1.3 `ShelterArtData.shelter_of`: `<chain>:<variant>` first (D8); verify: a unit test on a pinned hotel and a pinned dark lighthouse

## 2. The resort as data

- [x] 2.1 POIs `hotel_a_medio_hacer` (D4), `piscina` (D5), `planta_electrica` (2–4 drums, 1–2 fuel jugs); `PoiData.is_drawn_water` for any standing POI with a water item; verify: the pool stands a `Well` that never goes dry or waits, and the cave still lays its stack
- [x] 2.2 Items `agua_de_piscina` and `agua_hervida` (D6); `ItemData.cook_prompt_id`, `Asador` reads it, `hud_text` `boil_put` and `draw_water.piscina` (D7); verify: unit tests on the drink, the sickness, the revive and the prompt words
- [x] 2.3 The variant `hotel` in `storm_family.tres` (D3): names, description, landing line es/en, Rosita absent, the shell as signature, the pool and the shed, the almendrón and board rows, route count 3–4, walk bands; verify: the 400-seed weight test and the 200-seed probe with the hotel pinned (record attempts and fallbacks in design.md)
- [x] 2.4 Pin the standard in the tests that read the family on chosen seeds (D10: `test_el_ciclon_net`, `test_los_rayos_solo`, `test_los_rayos_net`, `test_la_iguana_solo`); verify: those and `test_el_ciclon.gd`, `test_el_ciclon_solo.gd` pass

## 3. Art

- [x] 3.1 Hand-draw the hotel's shell (48×64), the pool (48×32), the generator shed (32×32) and the two cup icons; build them with temporary recipes; append the recipe rows and licence blocks; verify: the art checks and `python3 -I -m unittest discover -s tools/art -p 'test_*.py'` pass
- [x] 3.2 `hotel_shell.tscn` and its `shelter_art.tres` entry; the pool's `fitting_frames`; the shed's decor; verify: a pinned hotel draws the shell over its roofed cells (art test lists and counts updated)

## 4. Tests and run bot

- [x] 4.1 `test_el_hotel.gd`: the variant data, the generation (shell, pool, shed, routes in the table), the standard unchanged, the weights, 200 seeds without a fallback, the shell's roof as shelter, the pool's endless draws, pool and boiled water, the sticks' word, the shelter art; verify: passes
- [x] 4.2 `test_el_hotel_solo.gd`: one offline player through the shell on a storm key pinned to the hotel: the name and the line, no Rosita, the shell, the pool and the shed stand; draws pool water, boils it on a fire's sticks and drinks it; sits out the hurricane under the shell's roof unhurt; verify: passes
- [x] 4.3 `test_el_hotel_net.gd`: host and client land on the same hotel; the client's draw from the pool through the host; the client boils pool water on a fire's sticks; the client's player under the shell is spared by the hurricane; verify: passes
- [x] 4.4 Run bot (D9): draws pool water; all but the novice boil it on the sticks before drinking; the report counts the cups boiled and the sick rolls; verify: a careful lane on a pinned hotel seed boils cups and `test_run_bot.gd` passes

## 5. Bands and docs

- [x] 5.1 Bands (D11): resort against standard; record in design.md "Bands"; verify: the table is filled and each lane is checked against its target
- [x] 5.2 Docs: `docs/ISLANDS.md` (storm key, Chain variants "Built as"), `docs/ITEMS.md` (both cups), `docs/CONTENT_MANIFEST.md`, `TASKS.md` (the resort follow-up, the almendrón's storm-resort line); verify: each names what was built and what is left (the dogs, the botija, the apagón)
- [x] 5.3 Final checks: import twice, smoke, the affected unit tests, the art tests, `openspec validate el-hotel`; verify: all clean

## Workflow follow-up

- After the iguana's PR merges: rebase only this change's commits onto main, open its PR, merge when green.
- Hand-off via the coordinator: the storm key may be the resort (no Rosita, the hotel's shell as the shelter, the pool, more routes); a test that needs the family pins the standard.
- Next: the resort's feral dogs (their own change), then the coast cay's village.
