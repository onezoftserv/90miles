# Tasks: la-marea-baja

- [x] 1 Tests: `test_la_marea_baja_solo.gd` (1 player, offline: no fire on the band at low tide, dry beach still takes it; a king-tide run refuses its flood ground; another run does not; the grids follow the king tide; a flag left from the sandbar floods nothing on the coast cay)
- [x] 2 `GridTerrain.tidal`, `SitePlacer.is_tidal` in `ground_fits` and `_fits`
- [x] 3 `TideKeeper`: mark the band; mark or unmark the flood with the run flag; king-tide cells in `_push_nav` and `_unstick`; `king_ground` from `furnish`
- [x] 4 Related suites locally (tides, king tide, final bar, fires, crafting, pit, raft site, sandbar, run bot)
- [x] 5 Full GUT in CI (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)
