# Tasks

## 1. The hole painter and the variant

- [x] 1.1 `ReefRingPainter.paint` and `land_of` take an absolute extra for the rank cut (default 0); `BlueHolePainter` (layout rule `BLUE_HOLE` in `IslandGenerator`'s table) cuts the disc, the brackish ring and the rock rim at the widest land 7 cells from the sea, recomputes land, land count and `to_water`, and fails an attempt with no room. Verified by `test_el_hoyo_azul.gd`: the cut counted from the rule (37 deep, 32 brackish, 40 rock); an attempt with no land 7 cells from the sea paints nothing; 20 seeds with the blue hole pinned build with no fallback, each with one body of water shut in by land, of 37 deep and 32 brackish cells, no deep cell beside land, rock all round the ring and the land count in range; the hole builds at islands 4 to 6 too.
- [x] 1.2 `pois/hoyo_azul.tres` (`LAGOON_EDGE` on rock, standing, the sign's two lines, `dive_count` 3 with the new `dive_s`, `dive_reach_tiles` and `dive_prize_id` fields on `PoiData`) and the variant `hoyo` on `reef_traps.tres` (weight 0.5, name, description, landing line, the hole as its signature, `poi_walk_s`, overrides {layout_rule, guaranteed_poi_ids with the traps in the cave's place}). Verified by tests: the draw comes on 25–42% of 400 seeds at a reef index; a pinned hole places `hoyo_azul` on the rim, the traps and no cave; the standard reef's text and hash are unchanged for seeds 1–5; the variant's overrides are sound (`override_problems`) and the content validator passes.
- [x] 1.4 `TerrainQuery.open_sea` and `CreatureNav.open_sea` (design D10): `CreatureSpawner._offshore_spots` and `IslandRoutes.shore_water_cell` skip water shut in by land. Verified by tests: on a pinned blue hole no reef shark, tiger, barracuda or patrol boat spawn cell lies in the hole and a carrier's shore water cell is on the open sea; the open sea runs through mangrove roots (a pond behind them is the sea's, as the maze's are); a standard reef has no water shut in by land, so its cells are the ones they were.
- [x] 1.5 Tests start on the standard reef (design D12): the GUT pre-run hook holds `reef_traps` at its standard as it holds the crescent, and `ChainVariants.unpin(chain_id)` frees one chain; the hole's tests pin it, its draw and co-op tests unpin the reef alone. Verified by the batches: the suites that pick reefs by run seed read the standard reef again (`test_reef_growth`: run seed 1 draws the hole at island 4).
- [x] 1.3 The import, the smoke run and the island-generation batch (`test_island_*`, `test_reef_*`, `test_chain_variants`, `test_content_validator`, the variants' tests) pass.

## 2. The lionfish

- [x] 2.1 `StaticHazard.touching`: a hazard whose domains name `DEEP` touches swimmers in any water. Verified by tests: a lionfish touches a swimmer on deep water; urchins do not; the stingray and urchins' shallows tests still pass.
- [x] 2.2 `creatures/pez_leon.tres` (data of design D7), its libreta row, its posts row appended last in `creature_posts.tres`, and its hand-drawn sheet through `tools/art` (licence and credits). Verified by tests: a pinned hole has 5–7 lionfish on its brackish ring 2 or more apart and the standard reef none; a touch costs 15 health and drives thirst ×1.5 for 60 s; one spear blow from 1.5 tiles kills it and lays a raw fish; the art checks and art unit tests pass.
- [x] 2.3 The import, the smoke run and the creature batch (`test_creature_*`, `test_los_erizos`, `test_lo_que_se_pisa*`, `test_la_cantera*`, `test_los_gemelos*`, `test_apuntes`, the art tests) pass.

## 3. Diving for the outboard

- [x] 3.1 `HoleDive` (furnished on every peer where a placed POI asks for dives): the middle from the POI's water, the host's dive count by time in reach, the notice RPCs, the prize laid by `HeavyLoads.lay` on the rim. Verified by tests: three dives of 3.5 s at the middle raise the outboard on the rim; a 2 s dive, a dive 2.5 tiles out and a swim on top count nothing; a long dive counts once and two divers' dives add up.
- [x] 3.2 The import, the smoke run and the heavy-find batch (`test_lo_pesao*`, `test_el_lanchero`) pass.

## 4. The outboard on the raft

- [x] 4.1 `ModifierData.Stat.VESSEL_MOTOR_SHARE` (appended), `CrossingTuning.motor_min_left_s`, `MotorPush` (the cut and the spent fittings), `Crossing.launch` (cut after the tow on the host, spent fittings on every peer), the content validator's vessel stats, and `recipes/raft_fuera_borda.tres`. Verified by tests: a 200 s plan with beats at 40, 100 and 160 s becomes 130 s with beats at 30 and 90 s; the tow and the motor make 84.5 s; a raft without it keeps its plan; a launch spends the motor and cuts the host's plan by its share; an outboard carried to the fitting job goes in.
- [x] 4.2 The import, the smoke run and the crossing batch (`test_crossing*`, `test_el_lanchero`, `test_vela_de_lona*`, `test_el_cajon*`, `test_craft_list`, `test_art_balsa`, `test_data_classes`) pass.

## 5. Solo, co-op, run bot and docs

- [x] 5.1 `test_el_hoyo_azul_solo.gd` (exactly 1 player, offline, through the shell on a real blue-hole seed): the landing line once and the map's name; the sign; three dives raise the outboard; rolled alone to the raft and fitted with 2 rope; the next crossing's plan is cut and the motor is spent; a lionfish touch and the spear.
- [x] 5.2 `test_el_hoyo_azul_net.gd` (host and client): the same hole and lionfish on both peers; the client's dives counted by the host, the notices and the outboard on both; a client touching a lionfish is hurt on the host.
- [x] 5.3 Run bot: confirm it needs no rule (it walks round the hole and swims round seen lionfish); probe careful seeds with the blue hole pinned and record the lionfish touches. (No rule for the hole. One fix the hole's shapes showed: no palm or pick-up beside a seen hazard the bot steps away from, design D11. The bands count the runs a lionfish ended.)
- [x] 5.4 Docs: `docs/ISLANDS.md` (the blue hole's "Built as"), `docs/BESTIARY.md` (row 19 as built), `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- [x] 5.5 Bands (frozen copy, paired by seed, the blue hole pinned on every reef against the standard reef): careful 1 player, veteran (`--meta=0`), careful 4 players, novice; recorded in `design.md`, `docs/ISLANDS.md` and `TASKS.md`; tuned only if out of band. (Careful 26/40 against 23/40, veteran 22/40 against 23/40, four 9/20 against 10/20, novice 0/20 on both; no run ended to a lionfish; nothing tuned, design D13.)
- [x] 5.6 Final checks: import twice, smoke, art checks, the change's tests and every batch above, `openspec validate el-hoyo-azul`.

## Workflow follow-up

- Archive the change once it merges (`/opsx:archive`).

The batch and final-check boxes (1.3, 1.5, 2.3, 3.2, 4.2, 5.6) were ticked at the archive (2026-12-15): the whole GUT suite in CI's three shards passed locally on the PR head and in CI on PR #283 (with the import, the smoke run, the tool tests and the four-player co-op run), after the three fixes the full run found (the album's sight line, the raft list's rows, the libreta note's swear).
