# Tasks: primera-hora

- [x] 1 `Objective.for_site`: a staged site's goal from `stage_missing_items`, as the prompt
- [x] 2 `IslandRoutes.start_for`: a launch in the boat's sight warns on the first press (`SEEN_DAY`, `SEEN_LIGHT`); a second within `SEEN_CONFIRM_S` (6 s) is the seen launch
- [x] 3 Two refusal lines in `hud_text.tres`, one row each
- [x] 4 `LaunchSight.waits_for_dark`, read by the objective and by the stay clock; the stay clock holds while it is true
- [x] 5 The boat's first lesson, the soldier's hint and the second level's call rewritten to the real rules
- [x] 6 Tests: `test_primera_hora.gd` (1 player, offline); the launch, objective and vigilance tests follow the two presses, the stage and the held clock
