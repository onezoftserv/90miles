# Tasks: los-prismaticos

- [x] 1 `binoculars_swim.tres`: one pair of binoculars as an island find; found with them in hand on a clear day; not offered on the last island
- [x] 2 `RouteData.offered_on_last_island`; `IslandRoutes.setup` leaves such a route out on the journey's last island; `SandbarIsland` passes it
- [x] 3 The binoculars' verb: `UseAction.LOOK_OUT`, "Otear" / "Look out"
- [x] 4 The swim's hint in `reef_traps.tres`
- [x] 5 Tests: `test_los_prismaticos.gd` (4, solo); route, crossing, sandbar, item and bot suites re-run
- [x] 5.1 `test_item_sources.gd` (todo-aparece): the binoculars come off `WAITS_ON` and the swim off `ROUTE_WAITS_ON`, now that the swim lays them as an island find (`RouteData.island_finds`); an empty `ROUTE_WAITS_ON` passes
- [x] 6 Host and three clients: the four-player co-op check (`tools/net/coop_full_run.sh`, seed 1) passes on the whole stack of review fixes
