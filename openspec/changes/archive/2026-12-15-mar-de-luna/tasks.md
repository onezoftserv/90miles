# Tasks: mar-de-luna

- [x] 1 Data: `sea_darkness`, `sea_night_sight_tiles`, `glint_tiles`, `beam_glint_step_tiles` in `light_tuning`
- [x] 2 `NightDarkness`: the ridden crossing sets the sea's darkness and sight; `sea_glints` for lane beats, the cutter and the shore lights
- [x] 3 `Crossing.ridden_by`, `CrossingCutterLook.glints`, `FalseShoreView.glints`
- [x] 4 Lights ordered own sight, fires, lamps, glints; `screen_lights` culls off-screen pools and caps at 24
- [x] 5 Tests: `test_mar_de_luna.gd` (6, solo); the chismosa, cutter, false lights, a-bordo, crossing art, lights and searchlight suites re-run
- [x] 6 `capture_crossing.gd --night` with the cutter frame; night frames checked
- [x] 7 Host and three clients: the four-player co-op check (`tools/net/coop_full_run.sh`, seed 1) passes on the whole stack of review fixes
