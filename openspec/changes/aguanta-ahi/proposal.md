# aguanta-ahi: "hold on" never makes you let go

## Why
Played from the title as a newcomer, in both languages. Twice the swell swept me off while I was doing what the game said.

Tied to the raft, "Swell on the left! Hold on!" shows, and the only prompt on the screen is the hold on [E], which is "Untie from the raft". Holding on unties you 4 s before the wave. And loose, the line leaves the moment you take the lashings, so nothing says how long to hold: I let go after 3 s, and the wave came 6 s after the call.

## What Changes
- Nobody can untie while a called swell is on its way; the prompt is not offered.
- A tied rider reads that they are safe as they are, for a swell and for a squall.
- A rider who holds on reads "Don't let go till it passes!" until it lands. Letting go brings the call back.

## Impact
- `rescue_point.gd`, `crossing_swell.gd`, `swell_tuning`, `crossing_text`, `crossing_hud.gd`.
- Specs: crossing.
- The swell's lead, shove and hits do not change.
