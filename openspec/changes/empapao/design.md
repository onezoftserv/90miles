# Design: empapao

## Shape

- `SoakTuning` (`game/scripts/components/soak_tuning.gd`, a plain `Resource` like `AnimoTuning`; not a content-model class) holds every number; `game/resources/soak_tuning.tres` is the only place they live. `rate(context)` is the one rule: wetness per second for a `MeterContext`. `lighting_time(recipe_id, seconds, soaked)` is the wet-hands rule.
- `SurvivalMeters` gains `soak` (loaded lazily in `_init`, never a preload), `wetness` (a plain synced float, like `bleeding_left_s`), `set_wetness()` (clamps and sets or clears `Status.SOAKED`), and two private steps in `tick`: `_soak` before the heat, and `_soaked_heat`, which scales only a rise. `SurvivalRules.next_heat` is not changed, so its tests stand.
- `MeterContext` gains `raining` and `drying_fire`. `ClimateState` gains `rain`, written by `WorldSky._write_climate` from `WeatherData.rain`; `PlayerBody._meter_context` copies it and asks `_near_lit_fire` only while the player is wet.
- `Crafter.recipe_time` passes its result through `_wet_hands`. It is the one place the bench's craft, the build site's work and the ground craft's hold all read, on every peer.
- `player.tscn`'s synchronizer gains `SurvivalMeters:wetness` (always, at spawn).
- HUD: a third `StatusRow` ("Soaked") in `meters_hud.tscn`; `MetersHud` switches it with `statuses_changed` and fills it with `wetness_ratio()`. Its 7×7 drop is built from pixels in the HUD palette by `SoakLook.icon()`, so no art file or kit entry is added.
- Figure: `BodyMarks` (the HUD layer that already draws the marks over players) draws `drip_count` drips of 1×2 px beside the shoulders of every soaked body that is not swimming or diving. They fall on the marks' own clock; with "Reducir destellos" they hang still.

## Decisions

1. **Wetness is host state with one synced float.** A client needs it only for the bar. The status bit already travels in `status_flags`.
2. **Getting wet is fast, drying is slow.** Two seconds in the water is a full soak, so a quick dip and a long swim are the same; what varies is where the player dries.
3. **"In the water" is `swimming`, or `in_water` when not at sea.** A crossing's deck stands on sea cells; riders must not be soaked by them.
4. **Shade keeps the rain off** (`MeterContext.shaded`: the hut, a palm's canopy, the raft's toldo), the same flag the heat reads, so a shelter does two jobs with no new query.
5. **Only a rise in Calor is scaled.** Scaling the fall would make wet players cool slower in shade.
6. **The fire recipes are named in the tuning** (`slow_recipe_ids`), so `RecipeData` and the recipe files are not touched and a new fire recipe is slowed by adding its id to the data file.
7. **The cured float is kept.** When the status clears, `ChangeFloats` shows "Sin ropa mojá" as it does for any status; it tells the player their hands are dry.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study). No code, data table, number, name or text is copied from any game.

- **Don't Starve Together** (wiki pages as named in `docs/REFERENCE_DST.md`, in our own words):
  - *Wetness/DST*, *Wetness*: a wetness gauge shown only while wet, filled by rain and by water, with cover cutting the gain; a fire dries the player faster; being wet changes how hot or cold the player feels. Borrowed: a level that shows only while it applies, rain and water as the two sources, cover keeping rain off, a fire drying faster, and the link to temperature, turned round for the tropics (wet is cooler, which here is good). Rejected: tools slipping from wet hands and a mood cost for wet clothes, because our players are wet most of the time; faster spoilage and shorter-burning wet fuel, left for a later change.
  - *Rain/DST*: rain as the source. Borrowed as the squall's `rain` flag.
  - None of its numbers, names or lines are used.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: the project's notes record water tiles that put out burning and (in Brogue) deep water that makes the player drop items; none keeps a "wet for a while" state on the player. Nothing is borrowed. Checking their sources is open (tasks.md 5.2).

## Risks

- A soaked player's slower Calor helps at noon, so a dip before midday work is now worth it. That is intended; if it makes the hat and the shade pointless, lower `heat_rise_factor` toward 1.
- The run bot swims between tasks and lights fires. Its pinned seed is run in tasks.md 4.3.
