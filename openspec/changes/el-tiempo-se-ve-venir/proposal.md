## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). The review of what moves found one pattern through all the weather: it was an overlay on a world that did not react to it, and the big changes happened in one frame. A squall went dark between two frames. Rain was one flat sheet that slid at a stroll and never touched the ground. The wind was even scratches with no gusts, and palms stood upright in a hurricane. The hurricane had no build-up and blew like a squall at night. The mark of a lightning strike that takes 20 health was nine single pixels, and the bolt a still worm that left nothing. Dusk stood still for 40 seconds and then night fell in 6.

## What Changes

- **The light changes in seconds.** A weather's tint comes over the screen and leaves it over its data's `tint_ease_s`, and ends where it always did. The veil of a building squall crosses the view as the edge of a cloud's shadow, one step at a time.
- **Rain in planes, that lands.** Far rain and near rain, fast, each down its own slant; crowns on the ground, rings on the sea, bounces on a roof. It comes on and thins out.
- **Gusts.** A front crosses the island from the east: the rain thickens behind a leaning edge, streaks fly in bunches, palms bend further, and leaves, sheaths and fronds are torn off the land.
- **Palms bend in every storm**, west, hardest in the hurricane, and a palm shakes before its coconut drops.
- **The hurricane is seen coming**: a green sky that deepens in steps over a slack sea and dead air, then the cloud's edge, the first wind and rain in the last seconds, then rain that flies almost flat.
- **Lightning warns and strikes.** The mark is sparks that close on the spot and climb from it; the bolt is a forked stroke, a gap and a thin second one, with a glow that breaks up and a burnt spot on the ground.
- **Thunder far off lights the sky**, twice, faintly.
- **Dusk slides** and the night closes in over its first seconds, to the same dark.
- **A norte's grey** is there from the first frame of an island reached under it, and closes over slowly when it comes.

## Impact

- Specs: art-pass (five added; "Squall on screen", "The squall builds on screen", "Palms lean in the trade wind", "Lightning on screen", "The flash and the thunder", "Scrolling sea", "Reduced flashes cover every blink" modified), weather-daynight ("Day cycle", "A readable night and dusk", "No tint blend behind a fade", "Night darkness" modified).
- Code: `SkyEase`, `CloudVeil`, `RainPlane`, `WindGust`, `WindStreaks`, `WindLitter`, `SkyFlicker`, `BoltArt`, `ScorchMarks`, `NightFall` (new); `RainOverlay`, `StormOverlay`, `StormRamp` and its tuning, `PalmWind`, `LightningView`, `DayNightTint`, `WeatherVfx`, `WorldSky`, `NightDarkness`, `SeaPaceDriver`, `StructureLook`, `CocoDrops`.
- Data: `hurricane_ramp.tres` (new), `storm_ramp.tres`, `day_cycle.tres`, `light_tuning.tres`, `lightning_tuning.tres`, `squall.tres`, `huracan.tres`.
- Art: `tools/art/storm.py` draws nine sheets into `game/assets/art/fx/`; `fx/rain.png` and `fx/splash.png` are gone.
- Drawing only: nothing here moves a body, changes a time, a hit or a roll, and nothing new is sent. A night's first 14 seconds are lighter to the eye than before and a dusk's last 20 darker.
