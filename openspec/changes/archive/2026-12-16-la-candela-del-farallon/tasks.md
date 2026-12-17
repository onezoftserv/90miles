# Tasks

## 1. The beacon and the boat

- [x] 1.1 `ConditionData.Kind.BEACON_LIT` (appended) and `ConditionCheck` (D3); `CandelaTuning` and `candela_tuning.tres` (D5); verify: unit cases for the kinds' order (the old ones keep their numbers) and the tuning's values
- [x] 1.2 `CandelaKeeper` (D2): stood by `SandbarIsland.furnish` where the ground holds a beacon ground, `beacon_lit()`, `lit_on(session)`; verify: unit cases (a fire on a cliff cell is a beacon, one on rock or put out is not, an island without cliffs stands no keeper and reads false)
- [x] 1.3 `RouteData.sure_when` and the hail in `IslandRoutes` (D3); `RouteRefusal` reads an either-or rule's first part (D3); `routes/fishing_boat.tres` (the signal rule, `sure_when`); verify: unit cases (sure while a beacon burns, the hour not marked asked; the refusal "Sin candela al lado no te ven."; the Gulf Stream's navigator refusal unchanged), and `test_fishing_boat_route_solo` passes unchanged or with dated comments
- [x] 1.4 Import twice, smoke run and the touched suites (`test_fishing_boat_route_solo`, `test_rutas_claras`, `test_content_validator`, `test_data_classes`, the new unit file); verify: clean

## 2. The guard

- [x] 2.1 The keeper's count on the host (D4): night seconds while a beacon burns, the flag once a stay, `seen`; `cutter_tuning.tres` `radio_flags` gains `candela_farallon_vista`; the flag's line in `hud_text.tres` (D6); verify: unit cases (20 s of night set it, day and dusk do not, a beacon put out keeps its seconds, two beacons count once, once a stay; the cutter radioed by it)
- [x] 2.2 Content check (D5): no beacon ground, water ground, seconds not positive, no phase, a flag empty, without a line or not a radio flag; verify: fixture cases and the shipped content clean
- [x] 2.3 Words (D6): the rocky key's hint for the boat; verify: the chain loads, the hint in both languages
- [x] 2.4 Import twice, smoke run and the touched suites; verify: clean

## 3. Solo and co-op

- [x] 3.1 `test_la_candela_del_farallon_solo.gd` (1 player, offline, through the shell on a rocky key with the boat): a beacon calls the boat with no fire beside the hailer in an hour that would refuse; a fire on plain rock does not; a beacon burned 20 s into the night sets the flag and its line, and the next launch meets the cutter and clears it; verify: passes
- [x] 3.2 `test_la_candela_del_farallon_net.gd`: a client hails by the host's beacon and crosses; a client reads the flag's line once; verify: passes
- [x] 3.3 Import twice, smoke run and the touched suites; verify: clean

## 4. Bands and docs

- [x] 4.1 Bands (D8): heading the rocky key, the dawn patrol's tree against this one, the same seeds (careful 20, veteran 10, four players 10, novice 10); record in the design
- [x] 4.2 Docs: `docs/ISLANDS.md` §5 ("Built as", "Not yet"), `TASKS.md` (the follow-up struck, this change)
- [x] 4.3 Final checks: import twice clean, smoke 0 problems, `openspec validate la-candela-del-farallon`, the full suite in CI's three shards
