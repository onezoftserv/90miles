# Tasks: tarp-sail

Built on 2026-12-12 in the shared checkout, after `turtle-route`; first of the last three routes (`wreck-repair` and `gulf-stream` build on its drift and finds).

## 1. Data
- [x] 1.1 `game/resources/weather/brisa.tres` (trade wind: sails work, heat ×1, clear, scripted, 180 s, then calm); `squall.tres` followed by `brisa`
- [x] 1.2 `ConditionData.Kind.STRUCTURE_FITTED` (appended) and its reference folder; `RouteData.current_tiles_per_s`
- [x] 1.3 `game/resources/routes/tarp_sail.tres` (raft built, sail fitted, brisa; found in the brisa; all; raft 100; 45–60 s; current 1)
- [x] 1.4 `game/resources/drift_tuning.tres` (steered ×0.25, navigator rules, wrong wind ×3, overshoot 30 energy)
- [x] 1.5 `reef_traps.tres`: a `tarp_sail` row (weight 1, with a hint); the raft stays guaranteed

## 2. Code
- [x] 2.1 `ConditionCheck`: STRUCTURE_FITTED and SKILL_AT_LEAST
- [x] 2.2 `CrossingDrift` + `DriftTuning`; `Crossing` steps it on the host, sends it in the play state, writes it to the result and spends the overshoot's energy
- [x] 2.3 `IslandRoutes.launch_route` (the raft's variants) in `start_for`; `SandbarIsland._on_route_started` treats every route from the raft as its launch
- [x] 2.4 `IslandTravel._beached_result` skips an overshot raft

## 3. Tests
- [x] 3.1 `test_tarp_sail_route_solo.gd` (8, exactly 1 player offline): data, the reef roll, found in the brisa, the hand-over only with sail and brisa, steering/navigator/secret items, the wrong wind and the furl, overshoot (capped, energy, result), and through the shell: launched from the raft in the brisa and landed on the coast cay with the raft and its sail beached
- [x] 3.2 Drift over the network: `test_gulf_stream_route_net.gd` (built with `gulf-stream`) checks the play state's drift on a client
- [x] 3.3 Re-pinned with a comment: `test_weather_content.gd` (squall followed by brisa); the reef's route rows and hashes with `gulf-stream`

## 4. After
- [x] 4.1 Drift drawn at sea (the vessel sliding east, an overshoot line on the HUD) (`deriva-a-la-vista`)
- [ ] 4.2 Trade wind in the phase roll by chain, once chains weigh weather
