# Tasks: la-cuenta

- [x] 1 `EndingScene.pick` counts dead players; `fill` passes the dead and the vessel
- [x] 2 Vessel and loss slots: `pages`, `own_lines`, `vessel_lines`, `vessel_state`, `lost_count`, `vessel_of`
- [x] 3 Data: the three landing endings get `vessel_*` and `loss` states (raft lines keep their ids); Solo's head count
- [x] 4 Data: arrival one-liners for the sail, the Gulf Stream, the fishing boat, the wreck, the dolphins and La Vieja
- [x] 5 Tests: `test_la_cuenta.gd` (7, solo), `test_survivor_lines.gd` (every route has its lines); the Strait, Papo, Dayana, El Chino, death line and content suites re-run
- [x] 6 Host and three clients: the four-player co-op check (`tools/net/coop_full_run.sh`, seed 1) passes on the whole stack of review fixes
