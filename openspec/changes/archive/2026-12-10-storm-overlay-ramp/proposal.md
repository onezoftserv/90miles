# Proposal: storm-overlay-ramp

## Why

The squall has three synced moments (the forecast, the warning, the blow) but the screen has two states: clear, and full rain with a darker tint, which snap in and out. And a player who walks under the hut or raises a toldo sees exactly the same rain, so the shelter does not look like it works. The DST study lists "Storm overlay ramp" (wave 3): you should see the squall build and see the shelter help.

## What Changes

- **A build-up overlay, client-side.** A new `StormOverlay` under the day-night tint, beside the rain:
  - forecast: a thin grey veil and a few streaks of wind;
  - warning: the veil and the wind grow in 4 whole steps over the minute, and a light rain starts near its end;
  - blow: the squall's own tint and `RainOverlay` take over as before, with the wind at its most;
  - after: the veil and a light rain step back out in 3 steps over 18 s, on the overlay's own clock.
- **Shelter thins it.** While the viewed player's cell is shaded (the hut, a palm's canopy, the raft's toldo) everything the overlay draws and the squall's own rain are drawn at 35%, eased over half a second.
- **"Reducir destellos".** No wind streak is drawn and the thinning does not ease; the steps are unchanged.
- **Nothing is simulated or sent.** It reads the forecast flag, the warned weather and its countdown and the current weather, which every peer already has.

## Solo

It is drawing for whoever looks at the screen; one offline player sees all of it. `test_storm_overlay_ramp.gd` runs offline with one screen.

## Numbers (provisional, all in `game/resources/storm_ramp.tres`)

| What | Value |
| --- | --- |
| Strength at the forecast | 0.15 |
| Through the warning | 0.3 to 0.9 in 4 steps |
| After the blow | 0.6 to 0 in 3 steps over 18 s |
| Veil | the palette's track blue at alpha 0.3 × strength |
| Light rain | from strength 0.6, alpha 0.7 × strength |
| Wind streaks | 14 × strength, 10 px, 220 px/s |
| Under cover | × 0.35, eased over 0.5 s |

## Calls made without the owner (review after playing)

1. A veil drawn under the tint, not a change to `WorldSky.tint()`, whose value tests pin and other systems read.
2. The veil is off while the squall falls: the weather's own tint is the dark then.
3. Whole steps, not a smooth fade: the brief asked for steps, and a step is a tell the player can name.
4. The passing is the overlay's own clock; a player who joins just after a squall sees a clear sky.
