## 1. The level

- [x] 1.1 `NorteTuning` (`scripts/world/norte_tuning.gd`) and `resources/norte_tuning.tres`: first stage, thresholds, party stretch, stages per level, cloud level and tint, lines, hints, cue; `level_for`, `stages_at`, `clouds`, `line`, `hint`
- [x] 1.2 `WorldSky.norte` and `set_norte`; the optional `norte` key in `to_state`/`apply_state` (refused when not an int); `CoopSession.WORLD_STATE_TYPES`
- [x] 1.3 `CreatureSpawner` writes the level from `CreatureWorld.stay_s`, the island's stage and the party it began with (`norte_party`) each physics step, 0 in `_begin`, and sends the sky on a change

## 2. The bite

- [x] 2.1 `Crossing.launch` adds `Crossing.norte_stages(session)` to the island's stage before `CrossingPlan.roll`
- [x] 2.2 The grey sky: `SolarStill.sunny()` and `Tendedero.sunny()` answer false from the cloud level; `WorldSky.tint()` multiplies `cloud_tint` in

## 3. Telling

- [x] 3.1 `NorteWatch` (`scenes/ui/norte_watch.gd`): the line in a bubble on each rise (the notice row's hint when the player cannot speak), the rumble, quiet on a fall and under a screen
- [x] 3.2 `RunHud`: the watch made and bound beside `SquallForecast`; the weather window reads the hint after the squall's name and forecast

## 4. Run bot

- [x] 4.1 The careful bot's cup wait ends under the grey sky (`SolarStill.sunny()`); `--norte-hurry=1` (`RunBot._hurried()`, an experiment) ends it at level 1
- [x] 4.2 The run line prints the highest level reached on each island (`norte=[...]`)
- [x] 4.3 The bot's lit fires are pruned through an untyped loop before they are stepped (a fire freed with its island stalled a run at sea in a loop of script errors)

## 5. Tests and measure

- [x] 5.1 `test_el_norte_solo.gd` (1 player, offline): data, levels, sync, the solo stay, the rougher roll, the grey sky on the still, the rack and the screen, the HUD line and hint, a downed player
- [x] 5.2 Tune with the run bot (careful solo with the still) and measure every la-medida row; write the table in design.md "Result"
- [x] 5.3 `test_run_bot.gd`'s pinned seed still passes in the GUT context (re-pinned 39 to 14)
- [x] 5.4 Import twice, smoke, full GUT

## 6. Docs

- [x] 6.1 `GAME_DESIGN.md`: the norte under weather and the crossing ramp
- [x] 6.2 `TASKS.md`: the change and what is left (a hand playtest of the norte's timing)
