## Why

Every text on the screen was written down for three returning players over seven runs each. Most of what they still read word for word on run after run is orders and goals, which should stay alike. The rest was talk that nobody had varied: the loudhailer (nine hails, three a pass, up to three passes a run, so all nine in every run), the line each crossing opens with, the two pages before the Straits, the jobs named to free hands, a rock that hits, a swell held or not, the far smoke, the crabs' raid and the gull that rides on a head.

## What Changes

- The cutter has 27 hails instead of nine, so three runs of them pass before one comes back.
- The cutter's warning, the Gulf Stream's line, the far squall, the three jobs, a rock's hit, the course taken up again and the three lines of a swell have two more ways each. So have the Straits' two pages, with or without the fisherman, always both of one way.
- A second rock or a second swell on one crossing does not repeat the words of the first.
- What the player's own character says of the smoke inland, of the crabs and of the gull on their head has two more ways each.
- What one run shows several times has more: nine ways for a rock's hit, seven for the Gulf Stream's line and for a swell held, seven for the crabs, six for the bow and for holding on, five for the paddle and for being swept.
- 86 lines in Spanish and English. The plain line of before is still the first one a player reads.

## Capabilities

### New Capabilities

### Modified Capabilities
- `crossing`: "What a crossing says every time, in other words" added.
- `ui-shell`: "The smoke, the crabs and the gull in other words" added.

## Impact

`cutter_tuning.tres`, `crossing_text.tres`, `swell_tuning.tres`, `estrecho_tuning.tres`, `voz_propia.tres`; `crossing_hud.gd`, `crossing_jobs.gd`, `crossing_drift.gd`, `crossing_swell.gd`, `crossing_cutter.gd` and `estrecho_tuning.gd` ask `LineWays` for the words; `smoke_signs.gd`, `raid_warning.gd` and `perch_watch.gd` ask `OtrosOjos`. Words only: nothing is sent, and no rock, swell, squall or watch changes.
