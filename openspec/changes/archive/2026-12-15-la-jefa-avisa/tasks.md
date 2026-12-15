# Tasks: la-jefa-avisa

- [x] 1 `TigerHunt.ram_for(session, at)` and `rammer(session, at)`: only a tiger hunting within her hearing radius of the launch rams; every peer can ask (synced state on a client)
- [x] 2 `IslandRoutes.start_for`: no integrity cut; `departure_ram[route_id]` and `launch_rammed` when she heard the launch
- [x] 3 `TigerPass.applied` (her shark pass at `boss_pass_at_s`, past a squall's blow, lanes cleared `boss_pass_clear_s` either side, seeded side); `CrossingPlan.boss_beat`; `Crossing.launch(..., tiger_hit)`, `boss_pass`, `boss_hit`, `shark_hit_for`, the play state's "boss"
- [x] 4 Creature and scripted threats take `shark_hit_for(event)`
- [x] 5 Lines: `crossing_text.tres` `boss_west`/`boss_east` (40-glyph row), `hud_text.tres` `tiger_near` (29-glyph prompt), `el_tigre.tres` description and hint, the boss bar's line
- [x] 6 Boss bar under the rows and the libreta card (`TOP_PX` 94)
- [x] 7 Tests: `test_la_jefa_avisa.gd` (12, solo); the tiger, crossing HUD, shark, shoo, snapshot and prompt suites re-run
- [x] 8 Measure with the run bot (design.md)
- [x] 9 Archive after `el-tigre` (this change MODIFIES its requirement): done in that order on 2026-12-15
- [ ] 10 Host and client by hand; a played run by the owner
