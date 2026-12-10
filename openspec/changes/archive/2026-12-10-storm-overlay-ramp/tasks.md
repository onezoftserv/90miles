# Tasks

Built on 2026-12-10 in the wave-3 shared checkout. The calls are in proposal.md "Calls made without the owner".

## 1. Data and rule

- [x] 1.1 `StormRampTuning` and `game/resources/storm_ramp.tres`; `StormRamp` (stage, share, stepped strength). Verified by `test_storm_overlay_ramp.gd` (the numbers, the stage from the sky, whole steps only).

## 2. The overlay

- [x] 2.1 `StormOverlay`, added by `WeatherVfx._ready`: veil, light rain, streaks, the hand-over at the blow, the passing. Verified by `test_storm_overlay_ramp.gd` (build, blow and step back out; no passing for an overlay that saw no blow; the sky and its tint unchanged).
- [x] 2.2 Shelter: the viewed body's shaded cell thins the overlay and the squall's rain. Verified by `test_storm_overlay_ramp.gd` (thinning eases in and out; the rain's alpha; the veil; the shaded cell of the camera's body).
- [x] 2.3 "Reducir destellos": no streak, no ease. Verified by `test_storm_overlay_ramp.gd`.

## 3. Checks

- [x] 3.1 The existing weather, squall and mood tests (`test_mood_fx.gd` pins the rain under the tint).
- [ ] 3.2 Clone `reference/` and check the three roguelikes for any staged warning of a timed hazard; record it in design.md.
- [ ] 3.3 Look at it in a running game: the steps, the hand-over at the blow, the thinning under the hut and the toldo (no screenshot was taken in this build).
- [ ] 3.4 The full suite on the merged branch (run by the session that merges the parallel slices).
