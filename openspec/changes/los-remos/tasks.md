# Tasks

## 1. Care step holds and the reused starter

- [x] 1.1 `CareStepData.hold_s` (0 = the sighting's 1 s) and `RouteData.care_hold_at(given)`; `RouteSighting._apply_stage` uses it in FEED and `hold_time_for` divides it by `CompanionSkill.repair_factor_at` when `care_is_repair` (D3, D4); verify: unit cases for a step with a hold, a step without one (the wreck's nails stay 1 s with Papo near), and Papo halving the oar hold; `test_wreck_repair*`, `test_el_manglar*` and `test_turtle*` pass
- [x] 1.2 `PoiPlacer.place_starters` reuses a POI the island already placed with the row's starter id (anchor and centre, no cells, no loot) (D2); `IslandLayout._read_pois` skips a decor entry a start already listed; `CreatureSpawner.island_pois` lists such a POI once; verify: unit cases on a lighthouse with the rowboat row (one dock decor, one set of dock loot, the start on the dock's anchor, the text round trip) and the mangrove's skiff starter placed as before; `test_island_layout_writer`, `test_el_faro`, `test_el_manglar`, `test_el_viejo` pass
- [x] 1.3 Import twice, smoke run, the tests touched; verify: clean

## 2. The rowboat

- [x] 2.1 `routes/bote_remos.tres` (SIGHTING, bail 8 s `care_is_repair`, step `[hardwood, shovel_oar]` ×2 with `hold_s` 12 and prompt `oar_bote_remos`, `island_finds` hardwood 2, BOAT 120, 75–90 s, threats ×1, sharks and squalls ×0.75, no dump, not kept, board 5, reveal 10, seen at launch); verify: `test_los_remos.gd` reads every number, and `test_data_classes` and the content check pass
- [x] 2.2 `chains/lighthouse_caridad.tres`: the rowboat row (guaranteed, `starter_poi_id` `lighthouse_dock`, `starter_required`, the hint in Spanish and English), `route_count` 3–4; the dock's description (D8, D10); verify: over 200 seeds every island offers the raft and the rowboat and one or two others, every one accepted within its attempts with the start on the dock's anchor, the dark variant keeps it, and the hint passes the speech checks
- [x] 2.3 Words: `hud_text.tres` verbs and targets (`route_bote_remos`, `free_bote_remos`, `oar_bote_remos`), two arrival lines in `survivor_one_liners.tres` and the state in `test_survivor_lines.gd`; verify: the prompt reads "[E] Tallarle un remo al bote", the care line names "madera dura o remo pala", and `test_survivor_lines` and the speech tests pass
- [x] 2.4 Art (D9): `bote_remos.png` (six 48×32 frames: swamped, bailed, oars shipped) into `creatures/` with `bote_remos_frames.tres` in `sighting_art.tres` `route_frames`; `bote_remos_deck.png` (three 64×32 frames) into `structures/` with its frames in `structure_art.tres` `route_decks`; `muelle_faro.png` redrawn without the boat; hand sources in `tools/art/fixes/`, the sheets' recipes, both `License.txt` files, `docs/ASSETS.md`; verify: the art unit tests pass, the sighting draws each look by stage, and a capture of the dock shows the pier and the boat beside it
- [x] 2.5 Seeds and existing tests: the lighthouse tests that count its routes or pin a seed (el_faro x2, el_faro_apagado x3, la_farera x3, la_leccion x3, el_trato, rutas_claras, route_content); verify: they pass on this tree, each re-pin commented
- [x] 2.6 `test_los_remos_solo.gd` (1 player, offline, through the shell on a fixture journey: land on the lighthouse, find the laid hardwood, discover the boat, bail 8 s, two oars 12 s each with their prompts, launch, a boat of 120, land on island 5, no port opened) and `test_los_remos_net.gd` (host and client: the client bails and shapes both oars through the host, a joiner reads the care, the boat gone on both after the launch); verify: both pass
- [x] 2.7 Import twice, smoke run, the route, lighthouse and endings tests; verify: clean

## 3. Bands and docs

- [ ] 3.1 Bands: the careful lane on the first 40 lighthouse seeds (heading `lighthouse_caridad+main`) on this tree against the dark change's standard 25/40, paired; record in design.md; no tune unless a lane leaves its band because of this change; verify: the numbers are in design.md "Bands"
- [x] 3.2 Docs: `docs/ISLANDS.md` (the lighthouse's "Built as": the rowboat, Papo's oars; "Not yet" loses the rowboat), `TASKS.md`; verify: they name what shipped
- [x] 3.3 `test_run_bot.gd`, art tests, `openspec validate los-remos`; verify: pass

## Workflow follow-up

- Tell the endings thread through the coordinator: the keeper's rowboat is a route now (Caridad may want a line about her boat), and the lighthouse text moved.
- Archive the change after it merges.
