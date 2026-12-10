# Design: squall-pressure

## Shape

- `SquallPressureTuning` (`game/scripts/world/squall_pressure_tuning.gd`, a plain `Resource` like `DayCycleTuning`; not a content-model class) holds every number and line; `game/resources/squall_pressure.tres` is the only place they live.
- `SquallPressure` (`game/scripts/world/squall_pressure.gd`, `RefCounted`, pure) holds `value`, `goal`, `broken` (squalls broken so far) and `dry_left_s` (the grace or the rest still to run). `advance(delta, islands_reached)` spends the dry time first, adds `rise × delta`, and returns true when the value reaches the goal. `goal_for(tuning, run_seed, nth)` is a pure function of the run seed and the squall's number, so the goals need no stored generator and do not depend on how the frames fell.
- `WeatherCycle` owns one (`pressure`, null for a cycle built by hand, which then only rolls). At the end of `advance()` the host steps it while nothing is warned and the squall is not falling. When it breaks, the squall goes through the same `_begin` a rolled weather uses, so the 60 s horizon line, `weather_warned`, the duration and the hand-over to calm are untouched. `_start` of the pressure's weather, whatever started it, calls `pressure.rest()`: that is the whole "never back to back" rule.
- `forecast` is a flag on the cycle: set when `pressure.breaks_in_s()` falls to the lead (or at the break), cleared when the squall starts. `weather_forecast(weather_id)` fires on the rising edge. `WorldSky` forwards it as `changed`, so the host sends its sky state at once; the state gains an optional `forecast` key (0 or 1) and a client's `apply_state` hands it to `apply_forecast`. The pressure itself is never sent.
- `islands_source` on the cycle is a `Callable` the shell sets to `travel.get.bind(&"islands_reached")`: a callable on the travel node, so it turns invalid when the run's travel is freed and the cycle falls back to the first island's pace.
- `SquallForecast` (`game/scenes/ui/squall_forecast.gd`) is a HUD node like `RaidWarning`: it polls the session's sky, and on the rising edge plays the cue and makes the local player speak through `CoopSession.show_bubble` (local, no RPC). It writes nothing to the run.

## Decisions

1. **Time to break, not a share of the goal, sets the forecast.** The rise changes with the journey, so "90 s before the warning" is computed from the current pace. A player always gets the same 150 s between the knee and the rain.
2. **The goal is a hash of (run seed, squall number), not a draw from the cycle's generator.** The cycle's generator is replaced by tests and the run bot after the run starts, and a draw would tie the squalls to how many phase rolls happened before.
3. **Only the flag is synced.** The study suggested syncing the pressure as one number; nothing on a client needs it, there is no host migration, and a hidden number that never leaves the host cannot be read by a modified client. A joiner gets the flag in the join state.
4. **Any squall rests the pressure.** The crossing warns its own squall through `warn_weather`; counting that one too keeps "never two in a row" true at sea.
5. **The squall keeps `roll_weight = 1`.** `CrossingPlan` computes its own squall chance from the weather weights (`WeatherCycle.chance_of`). Setting the weight to 0 would have removed squalls rolled at sea, a crossing change this proposal does not make. The `PRESSURE` trigger alone takes it out of the phase roll.
6. **Lines live in the tuning file,** like the raid's warning line in `threat_tuning.tres`, not in a `DialogueData` set: they are a HUD cue spoken by whichever player is local, with no speaker id, state or condition, and `DialogueData`'s kinds and validator are another capability's.
7. **A bubble, and the weather window.** The bubble is the voice; it lasts 4.5 s and can be missed, so the weather window (already shown for a squall's name) carries "Viene agua" for the whole forecast. A player who cannot speak gets the hint on the notice row.
8. **Which line:** from the run seed, the day and the peer, stepping on so the same player never says the same line twice running. It is drawing; peers may say different lines.
9. **Build-up.** Only the cheap part: the existing thunder cue 20 dB down at the forecast (it is then heard again at the warning, quiet, and at the break, loud, by `RunSounds`). No tint or overlay ramp: `WorldSky.tint()` is pinned by tests and the study lists the ramp as its own idea.
10. **Numbers (provisional).** Grace 240 s; rest 180 s; goal 80 to 120; rise per second by islands reached 0.14, 0.15, 0.17, 0.19, 0.21, 0.24; lead 90 s. On island 1 the first squall is warned 13.5 to 18.3 minutes into the run and later ones 12.5 to 17.3 minutes after the last one ended; on island 6 that gap is 8.6 to 11.3 minutes. The old roll gave about one a day (12 minutes) on average with no floor or ceiling.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study). No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages as named in `docs/REFERENCE_DST.md`, in our own words):
  - *Rain/DST*, *Rain*: rain comes from a hidden world value that climbs at a rate set by the time of year until it reaches a rolled ceiling, which spaces rain out and keeps a new world dry at first; a crafted gauge reads the value as a forecast. Borrowed: the accumulator with a rolled goal, the dry start, the rate that depends on how far the game has come (our islands reached stand in for their seasons). Changed: ours resets at once and rests, instead of draining to a rolled floor while it rains, because a squall has a fixed 2 minutes; and the forecast is a character's remark for everyone, not a gauge someone must build. Rejected for now: rain intensity, faster fuel burn in rain, and the gauge as an item (listed in the study as optional).
  - *Seasons/DST*: a mild opening and harsher later stages. Borrowed as the per-island rise.
  - None of its numbers, names or lines are used.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's notes record no weather or forecast system in them, and none has one in the open air; nothing is borrowed or rejected. Checking their sources for "a hidden timer with a tell" (for example how each warns before a timed hazard) is open (tasks.md 5.2).

## Risks

- **Squalls at any hour change the run bot's runs.** The old squall could only start 60 s after a phase began; now one can be falling whenever the raft is ready, and the bot's attentive policy launches into any squall by day because the patrol is in port. Measured on copies of this checkout taken mid-wave (other changes in flux), attentive, solo: seeds 1 to 8 won 8 of 8 without this change and 4 of 8 with it; seeds 9 to 20 won 8 of 12 without and 7 of 12 with. The losses are rafts worn to 0 on arrival after a squall's hit at sea, and one capture the bot cannot recover from. `test_run_bot.gd` pins seed 1 as a win, and it loses now. Teaching the attentive bot to wait out a daytime squall moved seeds 1 to 8 from 4 to 5 wins in a trial; that edit is not in this change (the bot is run-bot's file). The lead should re-measure the table after the wave merges and re-pin the seed or retune (`rise_per_s`, or the squall's hit at sea).
- A squall can break in mid-crossing. The sky then rains but the crossing's plan, rolled at launch, holds no hit for it. This was already true of a phase-rolled squall.
- Peers may show different lines; the flag and the hint are the same for all.
