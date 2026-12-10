# Tasks

Built on 2026-12-10 as one of eight parallel changes in one checkout.

## 1. Data

- [x] 1.1 `SquallPressureTuning` and `game/resources/squall_pressure.tres` (grace, rest, goal range, rise per island reached, lead, cue, hint, six lines in Spanish and English). Verified by `test_squall_pressure.gd`.
- [x] 1.2 `WeatherData.Trigger.PRESSURE`; `squall.tres` uses it and says in its description that it is felt first. Re-pinned: `test_weather_cycle.gd` (the 1 in 4 phase roll became "the shipped squall is never rolled").

## 2. The pressure

- [x] 2.1 `SquallPressure`; `WeatherCycle.pressure`, `forecast`, `islands_source`, `weather_forecast`, `reset_pressure`, `apply_forecast`. Verified by `test_squall_pressure.gd` (certain, none at the start, never back to back, a scripted squall rests it, same seed same squalls, later islands sooner, frozen with `rolls_enabled = false`, a cycle with no pressure).
- [x] 2.2 `WorldSky.start_at(seconds, run_seed)`, the optional `forecast` state key, `WeatherManager.start(at_s, run_seed)`, `weather_forecast`, `is_squall_forecast()`; `CoopSession.WORLD_STATE_TYPES` gains `forecast`; the shell hands over the run seed and the islands reached. Verified by `test_squall_pressure.gd` and `test_squall_pressure_net.gd` (a client gets the forecast, the line and the squall; a joiner arrives into a forecast).

## 3. The forecast

- [x] 3.1 `SquallForecast` on the run HUD: the bubble, the notice-row fallback, the rumble, the weather window's hint. Verified by `test_squall_forecast.gd` (exactly 1 player, offline).

## 4. Documents

- [x] 4.1 `docs/GAME_DESIGN.md` §5 "El barómetro".
- [ ] 4.2 `TASKS.md` (lines handed to the lead; this change does not edit it).
- [ ] 4.3 The full suite on the merged checkout (run by the lead).

## 5. After playing (owner)

- [ ] 5.1 Re-measure the run-bot table and re-pin `test_run_bot.gd`'s seed, or retune (design.md "Risks").
- [ ] 5.2 Clone `reference/` and check the three roguelikes for timed hazards with a tell.
- [ ] 5.3 Play: is 150 s from the knee to the rain enough to matter and short enough to keep tension? Is one squall per 13 to 18 minutes on the first island too rare for the launch rule?
