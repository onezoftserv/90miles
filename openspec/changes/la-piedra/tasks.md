# Tasks: la-piedra

## 1. Cliff ground and the fall

- [x] 1.1 `CLIFF` in `IslandLayout.WALKABLE`, `PoiPlacer.LAND_TERRAIN`, `NpcPlacement`'s dry ground and `EXTRA_TERRAIN_GLYPHS`; every reef hash test passes unchanged
- [x] 1.2 `PoiPlacer` placement `CLIFF_TOP` (anchor on cliff)
- [x] 1.3 The fall: `PlayerBody` (host) harms a body whose step goes from cliff to water by `SurvivalTuning.cliff_fall_health` with `DeathCause.FALL`, once; a `fell` signal; the fall's death lines in `death_one_liners.tres`; unit tests (walk off, walk along, down/captive never fall)

## 2. The painter

- [x] 2.1 `RockColonyPainter`: windward coast, cliff band, lee beach, rock, shallows kept off the cliffs; `IslandGenerator.PAINTERS` maps `BIRD_CLIFFS` to it
- [x] 2.2 `ChainData.beach_look` and `TerrainView` drawing a chain's beach with another terrain's tiles

## 3. The chain, POIs, creatures and routes

- [x] 3.1 `chains/rock_colony.tres` (D4), its walk bands, routes (raft and binoculars always, the fishing boat rolled), ambient driftwood
- [x] 3.2 POIs `colonia_de_aves`, `cueva_de_la_radio`, `mojon`, `pocetas` (D5); the reef's `flotsam_line` on the beach
- [x] 3.3 `CreaturePostRule` `chain_ids`, `count`, `near_poi_id`, `near_tiles`; the colony's gull colony rule last in `creature_posts.tres`
- [x] 3.4 `ChainRouteEntryData.island_lays_finds` and `RouteFinds`; the cairn's binoculars
- [x] 3.5 The squall refill tops up a stack taken in part; `WaterRefill.RAIN` maps to the squall
- [x] 3.6 El loco de la radio: `npcs/el_loco.tres`, his look, `dialogue/el_loco_talk.tres`

## 4. Art

- [x] 4.1 Hand-draw the bird colony (48×32), the radio cave (48×32), the cairn (16×32) and the rain pools (32×16); recipe entries, built sheets, licence blocks in both `License.txt`; `tools/art/check.py` and the art unit tests pass
- [x] 4.2 `decor_art.tres` looks for the standing POIs

## 5. The fork

- [x] 5.1 `journey.tres` stop 4: `reef_traps`, `lighthouse_caridad`, `rock_colony` (weights 1, 1, 1, offered 2)
- [x] 5.2 Update the tests that read island 4's pool or pin a seed to reach the lighthouse or the reef at island 4

## 6. Tests

- [x] 6.1 `test_la_piedra.gd`: 200 seeds generate within the attempts (by hand, recorded in this design) and six seeds in the suite: bands, cliffs over deep water, contents, shade, the raft's parts, the text round trip, the deal, the posts
- [x] 6.2 `test_la_piedra_solo.gd`: 1 player, offline, through the shell: land on the stony beach (drawn as shingle); walk the cliff top unharmed; walk off and fall (10 health, cause `fall`, swimming); take the binoculars beside the cairn; drink from the pools, see a squall fill them again; the cave's shade; talk to El loco; turn island 3's post to the rocky key on the shipped journey
- [x] 6.3 `test_la_piedra_net.gd`: host and client: the same terrain; a client's fall harms once on the host and shows on the client; the pools refilled after a squall on the client
- [x] 6.4 Run bot: `--heading=rock_colony+main`; `test_run_bot.gd` passes (re-pin if the fork moves its seed)
- [x] 6.5 Bands: seeds 1–40 solo and 1–20 four with `--heading=rock_colony+main` and `--heading=main`; record in this design, tune if out of band
- [x] 6.6 Import twice, smoke run, the related unit tests and `openspec validate la-piedra`

## 7. Docs

- [x] 7.1 `docs/ISLANDS.md` §5 (built as), `docs/GAME_DESIGN.md` run length, `TASKS.md` (the rocky key ticked, follow-ups listed)
