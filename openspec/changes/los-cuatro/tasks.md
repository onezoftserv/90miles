# Tasks: los-cuatro

- [x] 1 Read the four-player losses: a patrol trace in the run bot (`--trace`: alerts, squads landing and leaving, soldiers' spots, captures with task and ground), counted over seeds 1-20 on main
- [x] 2 `CreatureSpawner`: keep a rule's rolled count apart from the party's extra boats (`_rolled_count`, `_count`); mark the rolled boats `PatrolRoute.sweeps`
- [x] 3 `PatrolRoute.sweeps`: `_watch_vigilance` arms the sweep only on a boat that sweeps
- [x] 4 Tests in `test_creature_spawner.gd`: solo, every boat sweeps (sandbar; a two-boat coast cay); a bigger party's extra boats never sweep; four players on the real sandbar meet the one sweep a lone player meets (fails under the old rule)
- [x] 5 Run bot: ride a crossing when part of the party sits captured or taken (`_split_at_sea`); lie low from a squad (`_lie_low`, `_hide_from`, `_squad_searches`, `_hides`, sneaking through cover); no eating while hidden; `devuelto` as the cause when the final crossing is caught
- [x] 6 Measure careful solo and four on main, the bot with the old rule, and this change; on main + agua-dulce for the water thread (design.md)
- [x] 7 The spawner, patrol, vigilance, capture and run-bot test files alone; import; smoke
- [x] 9 After merge: `_cover_ahead` returned an untyped array from a conditional expression, which aborted `_hide_from` on the rare search that ends with no clear cover (seen by the water thread); two plain returns now. Measured on main after los-parajes (design.md)
- [ ] 8 Host and client by hand; a played four-player run
