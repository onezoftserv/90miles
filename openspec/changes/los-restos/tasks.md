# Tasks: los-restos

- [x] 1 `CrossingTuning.salvage` in `crossing_tuning.tres`: 2 inner tubes, 3 driftwood, 1 rope
- [x] 2 `IslandTravel.salvage_kit`: set by `travel` when the beached raft is worn to 0 by the landing, taken by the `_load` it starts; a restart or release never salvages
- [x] 3 `BuildSite.put_in` (host, never past the recipe, pushed to clients); `SandbarIsland.salvage_raft` lays the kit on the site and the cajón's stacks round it (`salvage_cells`), keeping uses and freshness (`WorldItem.spoil_left_s`), opening a bundle
- [x] 4 `CoopSession.raft_salvaged` on every peer (`tell_raft_salvaged`, `receive_raft_salvaged`); the HUD's notice line `raft_salvaged`
- [x] 5 Tests: `test_los_restos.gd` (8, solo), `test_los_restos_net.gd` (2, host and client); travel, cajón, capture, site, HUD and bot suites re-run
- [x] 6 Host and three clients: the four-player co-op check (`tools/net/coop_full_run.sh`, seed 1) passes on the whole stack of review fixes
