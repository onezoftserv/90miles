## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). At sea the worst finding was the vessel: the raft, its mast, stove, paddles and riders were the same pixels second after second while the water ran past, so it read as a tile and not as a boat. A rock worth 40 of its integrity slid under the bow, under the planks and out of the stern with no contact. A squall's blow did not move it a pixel. The biggest wave in the game went under it as if it were painted on the sea floor. When it broke, it was gone in one frame. The sea did not slide when a player rowed, the sail was a board, the sargassum that holds the raft left no mark on it, and all the gulls beat their wings together.

## What Changes

- **The vessel rides the sea.** Every hull rises, sinks and rolls in whole pixels with everything on it, harder when the sea is up and hardest in a squall's blow. The big swell lifts and tilts it. One answer (`CrossingRide.at`) serves every vessel, board, fitting and rider, and works for any picture of a vessel.
- **Blows are seen.** A rock meets the bow, throws the hull back, throws up water and splinters and goes round it; debris comes apart; a squall's spray and a wave's water cross the planks; a waterspout spins the hull; the camera shakes by "Temblor".
- **A broken vessel goes down in stages**, and what can float the raft again stays afloat to say so.
- **The sea slides** as the vessel is rowed or drifts, the wake bends behind a turn, and after the big swell's shove the sea slides to its new place and does not jump there.
- **The sail is cloth**: it breathes, fills, ripples in a squall, hangs in fog, and is furled and set in three steps.
- **The sargassum hangs on the hull** while it holds it, and lets go tuft by tuft.
- **The gulls fly each their own way**, glide, cross over the vessel, and get out of the way of a waterspout and a squall.
- **A new leak bursts out** of its crack in three steps.

## Impact

- Specs: art-pass (ten requirements modified, "The vessel rides the sea", "Blows and what they throw up", "A broken vessel goes down in stages", "The sail is cloth", "The sargassum holds the vessel" and "The gulls fly each their own way" added).
- Code: new `CrossingRide`, `CrossingHits`, `CrossingWreck` and `CrossingWeed` in `crossing.tscn`; `RideTuning`, `RideMotion`, `VesselHull`, `BlowPath`, `SeaThrows`, `LeakGrowth`, `SailCloth` and `GullGlide` in `scripts/art`; a line or two in each look that stands on the planks or lies on the sea.
- Data: `ride_tuning.tres`. Art: six small pictures from `tools/art/ride_fx.txt`; no picture of a vessel is changed.
- Drawing only: nothing here moves a body, changes a time, a hit or a loss, or is sent.
