# Proposal: squall-pressure

## Why

The launch rule ("sal de noche o con turbonada"), the toldo, the rain catcher and the fire rules are all built around the squall, but a squall is a 1 in 4 roll at each phase: a run can see three in a day or none at all, and one can open a run before the player has learned anything. The DST study (`docs/REFERENCE_DST.md` "Rain as a moisture accumulator"; the study's "El barómetro" row) asks for a pressure that makes a squall certain, spaced and forecast.

## What Changes

- **Pressure instead of a roll.** The host keeps a hidden pressure. It stands still for a run's first 4 minutes, then rises every second of open sky, faster with each island reached, and breaks into a squall when it reaches a goal picked from the run seed. A squall (from the pressure or from anywhere else, such as the crossing's own) sets it back to zero and it rests 3 minutes before rising again. So a squall is certain, never follows another at once, never opens a run, and the same seed gives the same squalls.
- **The squall leaves the phase roll.** `WeatherData.Trigger` gains `PRESSURE`; `squall.tres` uses it. The phase roll stays for the weathers still to come (trade wind, fog). The squall keeps its roll weight because the crossing reads it for its own squall chance, which this change does not touch.
- **The forecast.** 90 s before the horizon line (so 150 s before the squall) the sky's forecast flag goes up, on the host from the pressure and on clients from the host's sky state. On each peer its own player says one of six handwritten lines in a bubble only that peer sees ("Me 'tá doliendo la rodilla. Viene agua."), a far rumble plays once (the existing thunder cue, 20 dB down), and the weather window reads "Viene agua" until the squall falls. A player who cannot speak (downed, last stand, dead) gets the short hint on the notice row instead.
- **Data.** `game/resources/squall_pressure.tres`: the grace, the rest, the goal range, the rise per island reached, the forecast lead, the cue, the hint and the lines (Spanish with English beside).
- **The API stays.** `WeatherManager.start()`, `follow()`, `stop()`, `sky.weather.warn_weather`, `start_weather`, `apply` and `rolls_enabled` work as before; `rolls_enabled = false` freezes the pressure too. `start()` and `WorldSky.start_at()` take an optional run seed.

## Solo

Everything is the same with exactly 1 player, offline: the pressure runs on the one sky, the one player says the line, nothing is sent. No rule here needs a teammate.

## Capabilities

- Modified: `weather-daynight` (MODIFIED "Weather states", "Weather sync", "Calm and squall data"; ADDED "Squall pressure", "Squall forecast").

## Impact

- New: `game/scripts/world/squall_pressure.gd`, `squall_pressure_tuning.gd`, `game/resources/squall_pressure.tres`, `game/scenes/ui/squall_forecast.gd`, three test files.
- Changed: `weather_cycle.gd`, `world_sky.gd`, `weather_manager.gd`, `weather_data.gd` (one enum value), `squall.tres`.
- Hooks outside the weather files: `coop_session.gd` (one world-state key, `forecast`), `game_shell.gd` (the run seed and the islands-reached source handed to the sky at run start), `run_hud.gd` (the forecast node, its screen flag and the weather window's hint).
- Balance: squalls now come at any hour, not only a minute after a phase starts. The run bot (`tests/helpers/run_bot.gd`) was tuned on the old stream; see design.md "Risks".
- Not here: a barometer item, rain filling the catcher faster, light rain before the squall, a visual build-up (the study's "Storm overlay ramp"), a squall cell at sea. No autoload is added.
