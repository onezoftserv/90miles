# Tasks: dolphins

Built on 2026-12-11 in the shared checkout.

## 1. Data
- [x] 1.1 `RouteData.StarterKind.SIGHTING` (no content reference) and the doc lines for `reveal_radius_tiles` and `success_chance`
- [x] 1.2 `game/resources/routes/dolphins.tres` (dawn, clear, energy 75, per swimmer, DOLPHIN_POD, drain 0.2, shark 0)
- [x] 1.3 `reef_traps.tres`: a `dolphins` row (weight 1, with a hint); the raft stays guaranteed
- [x] 1.4 `hud_text.tres`: `route_dolphins` verb and label

## 2. Code
- [x] 2.1 `ConditionCheck.clock_holds` for DAY_PHASE_IS and TIME_IN_PHASE (negative window bounds count from the phase's end); `ConditionCheck.weather_is_clear`
- [x] 2.2 `RouteSighting` (`game/scripts/routes/route_sighting.gd`): shows and is enabled only in the window; the host's use calls `IslandRoutes.start_for`
- [x] 2.3 `IslandRoutes.place_sightings` / `shore_water_cell`; `SandbarIsland.furnish` calls it after the routes are set up
- [x] 2.4 `IslandRoutes`: SIGHTING anchor (the carrier), discovery within `reveal_radius_tiles` while it shows, a 1 s discovery check on the host

## 3. Tests
- [x] 3.1 `test_dolphins_route_solo.gd` (8, exactly 1 player offline): data, the reef roll, the pod's cell and window, discovery by distance and time, the energy rule, waiting a day, no shark in the plan, and through the shell: found, followed and landed on the coast cay
- [x] 3.2 `test_route_sightings_net.gd` (host and client): the same sightings on both peers, a client's request follows the pod and a tired host stays, refused by day
- [x] 3.3 Re-pinned with a comment: the reef's route rows and rolled routes (`test_reef_traps_data`, `test_island_pois`, `test_island_generator_solo`) and the three reef hashes (`test_island_layout_writer`, `test_island_zones`, `test_reef_growth`), whose routes line changed

## 4. After
- [ ] 4.1 A dolphin pod sprite from the packs (or kitbashed) to replace the drawn fins
- [ ] 4.2 The Músico draws the pod closer; the pod drives off El Tigre (`docs/BESTIARY.md`)
- [ ] 4.3 The mangrove chain's dolphins "from the sand spit" (`docs/ISLANDS.md`) when that chain exists
- [x] 4.4 Decided: the 60 s dawn window stays for every party size (timing is the route's risk; a missed dawn costs a day, not the run). Revisit after a hand playtest.
