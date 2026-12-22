## 1. Rules

- [x] 1.1 `ConditionData.CHAIN_VARIANT_IS`, `ConditionCheck.chain_variant_of`, `IslandTravel.chain_variant`
- [x] 1.2 `FoundPage.variant_id`, read by `FoundPages.lay`
- [x] 1.3 `GeneratorData.start_flag` and `variant_id`, read by `Generator` and `PoiFittings.furnish`
- [x] 1.4 `EstrechoTuning.beam_flag_unkept`
- [x] 1.5 `WorldItem`: a pick-up effect waits for its own conditions

## 2. Content

- [x] 2.1 `items/lista_de_caridad.tres` and its hand-drawn icon, licence blocks, icon count
- [x] 2.2 `carta_de_caridad.tres`: the found flag on pick-up; both rows in `found_pages.tres`
- [x] 2.3 `lighthouse_tower.tres`: the lamp; its words in `hud_text.tres`
- [x] 2.4 Alfredo's greeting, the captain's two lines, Caridad's four ending roles and lines

## 3. Tests

- [x] 3.1 `test_la_luz_de_caridad.gd`: data, the pages fit, the beam's two flags, every ending
- [x] 3.2 `test_la_luz_de_caridad_solo.gd` (1 player, offline) and a case in `test_el_trato_solo.gd`
- [x] 3.3 `test_la_luz_de_caridad_net.gd` (host and client, ENet)
- [x] 3.4 Import, smoke, the touched and neighbouring tests, the Python tool suites; the full GUT suite in its CI shards

## 4. Docs

- [x] 4.1 `ISLANDS.md`, `CHARACTERS.md`, `ITEMS.md`, `CONTENT_MANIFEST.md`, `TASKS.md`
