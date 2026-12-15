# Tasks: la-experiencia

- [x] `ExperienciaTuning` and `experiencia_tuning.tres` (every number and the level lines, es and en)
- [x] `Experiencia` rules: next level, drain factor, downed and patrol seconds, island extras
- [x] `Perfil` experiencia section and `keep_run`
- [x] `GameState.experiencia_level`, set by the shell, sent in the world state, reset outside a run
- [x] Meters `world_drain_factor`; downed bonus set from the level
- [x] Patrol period reads the run's level (host and client view)
- [x] Extra driftwood and coconuts on the journey's islands, none on the secret cay
- [x] `LibretaKeeper.close_run` counts the run; the summary shows "La experiencia"
- [x] `test_la_experiencia.gd` (solo shell and a one-player reef)
- [x] Full GUT, smoke and import clean (ticked at the archive, 2026-12-15: the change is on main, merged through its pull request's CI)
