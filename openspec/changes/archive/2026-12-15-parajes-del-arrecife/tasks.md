# Tasks: parajes-del-arrecife

## 1. Data

- [x] 1.1 `ChainData.parajes` (`ParajeRulesData`), `ParajeData.chain_ids` (checked against `chains`), `ParajeRulesData.land_per_zone`
- [x] 1.2 Rules on `chains/reef_traps.tres`: zones 2-5, 900 cells of land a zone, empty 10, apart 14, keep 5, site 6
- [x] 1.3 `campamento`, `diente_de_perro` and `monte` name `reef_traps`; new reef-only `faro_muerto` and `palo_de_los_nombres`, signs in Cuban Spanish first

## 2. Dressing

- [x] 2.1 `ParajeDresser.generated`: dresses a `GeneratedIsland` (POI anchors and centres kept, hash and art key from `IslandLayoutWriter.digest`, POIs and report kept); the pool reads `chain_ids`; the count follows the land when `land_per_zone` is set; the dressed layout keeps every note of its base
- [x] 2.2 `IslandSource.reef_island`: generated, then dressed unless the seed is 0; `generated_island` and the worker thread (`prepare`, parajes loaded into the thread's catalog) call it
- [x] 2.3 `IslandLayoutWriter`: `tidepool`, `decor`, `sign`, `creature` and `shelter` lines after the rest, only for a dressed island; `parse` reads and checks them; the alphabet includes the dressing's glyphs and a terrain line may name dune; `ParajeText.word`, `unword`, `sorted_chars` public

## 3. Art

- [x] 3.1 `faro_muerto.png` (24x48) and `palo_de_los_nombres.png` (16x32): hand sources in `tools/art/fixes/structures/`, recipe entries in `structure_sheets.json`, built and rimmed by `tools/art/structures.py`, licence entries in both folders, upright looks in `decor_art.tres`; `tools/art/check.py` clean

## 4. Tests

- [x] 4.1 `test_parajes_del_arrecife.gd`: same seed same reef, seed 0 and a chain with no rules as generated, a dressed reef is another island, what the generator stood stays, everything reached on foot, island 6 gets more than island 3, no raft wood, each reef paraje stands its landmark, the empty ground about halved, the text carries the dressing and refuses bad lines, a reef dressed on a thread, a solo run lands on a dressed reef
- [x] 4.2 Tests that compared a travelled reef with the generator's island compare it with the dressed one (`ReefSamples.dressed`); `test_los_parajes` skips reef-only parajes where it means the handmade islands
- [x] 4.3 Full GUT suite, smoke, art tool tests, import twice; `test_run_bot` re-pinned from seed 14 to 39 (seed 14 leaves islands 3-5 within 3 minutes on the dressed reefs)

## 5. Co-op

- [x] 5.1 `test_island_generator_net`: host and client land on the same dressed reef; a mismatched client builds the host's dressed reef from its text
- [x] 5.2 Two programs, host and client, through island 3 (`COOP_PARTY=2 tools/net/coop_full_run.sh --islands=3`)

## 6. Measured with the run bot

- [x] 6.1 Careful solo and four, novice solo, veteran solo, seeds 1-20, reefs dressed against as generated (`--set=res://resources/chains/reef_traps.tres:parajes/zones=Vector2i(0,0)`); table in design.md D8

## 7. Shots

- [x] 7.1 Islands 3-6, as generated (`capture_journey --undressed`) and dressed, seeds 1-3, pick-ups and posts marked, plus close-ups of each paraje: `/mnt/project-files/parajes-del-arrecife/`

## 7b. With the ghost net

- [x] 7b.1 After `la-red-fantasma` (#193): `ParajeDresser._read` keeps each `route_starts` cell like a glyph; `test_a_route_starter_keeps_its_ground` (seed 1 puts the net on island 5); `test_la_red_fantasma_solo` travels to the dressed reef

## 8. Left for later

- [ ] 8.1 Hand playtest of the dressed reefs
