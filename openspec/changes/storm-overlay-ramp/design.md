# Design: storm-overlay-ramp

## Shape

- `StormRampTuning` (`game/scripts/world/storm_ramp_tuning.gd`, a plain `Resource`; not a content-model class) holds every number; `game/resources/storm_ramp.tres` is the only place they live.
- `StormRamp` (`game/scripts/world/storm_ramp.gd`, pure, static): `stage_of(cycle, weather_id)` reads CLEAR, FORECAST, WARNING or BLOW from a `WeatherCycle`; `warning_share(cycle)`; `strength(stage, share, tuning)` returns 0 to 1 and only ever moves in whole steps (`stepped`).
- `StormOverlay` (`game/scenes/art/weather/storm_overlay.gd`, `Node2D`, z 10, process mode ALWAYS like the rain): `WeatherVfx._ready` adds one as its child, so every scene with a `DayNightTint` has it and it is multiplied by the sky's tint like the rain. `step(delta)` follows the stage, starts the PASSING clock when a BLOW it saw turns CLEAR, eases the shelter's thinning and writes the same alpha to `WeatherVfx.shown` (the squall's `RainOverlay`). `_draw` lays the veil rect over the camera's rect, `fx/rain.png`'s light tile at the rain alpha, and the streaks: 1 px dashes on rows hashed with `TerrainArt.mix32` per time slot (no random generator).
- Shelter: the body the current `Camera2D` belongs to (the local player, or the teammate a dead player watches), asked `terrain.is_shaded(cell())`: the same query the meters and the stealth use, so the hut, a canopy and the toldo's deck all count with no new rule.

## Decisions

1. **An overlay, not the tint.** `WorldSky.tint()` and `DayNightTint.shown_tint()` are pinned by tests and read by the travel fade. A translucent rect under the same `CanvasModulate` gives the build-up without touching either.
2. **The veil hands over at the blow.** At strength 0.9 the veil is alpha 0.27 of a dark blue; the squall's `canvas_tint` then multiplies the scene by about 0.7. The two are close enough that the hand-over reads as one more step.
3. **PASSING is local.** The sky has no "just ended" state, and adding one would be a simulation change. An overlay that did not see the blow shows nothing, and a warning that comes to nothing leaves no passing rain.
4. **The squall's own rain is thinned through `modulate.a`,** set by the overlay on the node `WeatherVfx` shows; `RainOverlay` itself is not edited.
5. **Reduced flashes removes motion that crosses the whole screen** (the streaks) and the ease. The rain already falls with the setting on (art-mood-pass), so the light rain keeps falling too.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources; what follows is from the project's own notes (`docs/REFERENCE_DST.md`, the DST study). No code, data table, number, name, text or art is copied from any game.

- **Don't Starve Together** (wiki pages by name, in our own words):
  - *Sandstorm*: a storm with a place dims and narrows the view by degrees as the player goes in, and the right gear clears it. Borrowed: an overlay whose strength is a level, raised by how deep in the storm the player is (for us: how far along the squall is) and lowered by protection (for us: a roof or a toldo instead of worn gear). Rejected: slowing the player and shrinking the view, which would be simulation.
  - *Rain/DST*: rain that comes in at different strengths. Borrowed only as the light rain before and after the heavy one.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: turn-based with no weather overlay in the project's notes; nothing borrowed or rejected. Checking their sources is open (tasks.md 3.2).

## Risks

- The veil is a flat rect at z 10: it also greys a lit fire's glow a little during the warning. Accepted; it is at most alpha 0.27.
- A dead player watching a teammate sees that teammate's shelter, which is what they are looking at.
