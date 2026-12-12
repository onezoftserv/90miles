# Tasks: gulf-stream

Built on 2026-12-12 in the shared checkout, after `tarp-sail` (drift, overshoot, the raft's variants, `SKILL_AT_LEAST`) and `wreck-repair` (route finds).

## 1. Data
- [x] 1.1 `game/resources/routes/gulf_stream.tres` (raft built, compass, charts, Maestro or Navegación 2; found with the charts; finds compass and charts; all; raft 100; 40–50 s; current 2; overshoot 40)
- [x] 1.2 `reef_traps.tres`: a `gulf_stream` row (weight 1, with a hint)

## 2. Code
- [x] 2.1 None new: `IslandRoutes.launch_route`, `CrossingDrift`, `RouteFinds` and `ConditionCheck` SKILL_AT_LEAST come from the two changes before

## 3. Tests
- [x] 3.1 `test_gulf_stream_route_solo.gd` (7, exactly 1 player offline): data, the reef roll, found with the charts (not the map without north) and the instruments laid, only a navigator with compass and charts launches into the Stream (not the broken compass, not Navegación 1), a navigator who falls in is carried past the island, an overshot raft is lost while the rider lands, and through the shell: the laid instruments picked up, launched from the raft and landed on the coast cay with the raft beached
- [x] 3.2 `test_gulf_stream_route_net.gd` (host and client): the raft's launch hands over to the Stream on both peers with both riders, and the host's drift reaches the client
- [x] 3.3 Re-pinned with a comment: `test_reef_traps_data` (8 rows), `test_island_pois` and `test_island_generator_solo` (the new rolled routes), `test_island_zones` and `test_reef_growth` (hashes); `test_island_layout_writer` needed no change

## 4. After
- [ ] 4.1 The Stream on mid and far crossings for every route, once bands are built
