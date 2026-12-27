## Why

Found on a whole run of two, in English with large letters, looking for words over words (seed 9861): somebody had just dug up the time capsule, and its letter was up under the clock. A friend under it said "Thanks, asere!", the player was saying a long line that stood below them, and a companion called out "You're not requesting anything, you built it!". The space between the letter and the bubble was three pixels too low for that window. A call looks for a free height straight over or under whoever says it; it found none, and lay for almost two seconds on the last row of the letter. There was a clear place a step to the right.

In the same picture three lines floated over the player with no room for them, "-1 Knife", "+9 Hunger" and "+10 Energy", and the second and the third were written on the first. One's own changes are written with room or without, but with none they all started from the same spot over the head.

## What Changes

- A call with no height free over or under its speaker stands beside what is in the way, at the nearest place that is clear of the HUD's windows, the bubbles, the prompt and the other calls. Only with no clear place at all does it cover anything.
- A line that floats over the player with no room for it still keeps off the lines that are up already: each has its own row.

## Capabilities

### Modified Capabilities

- `guardacostas-stealth`: "Call windows".
- `survival-meters`: "Change floats over the body".

## Impact

`game/scenes/ui/call_windows.gd` (`place_off`) and `game/scenes/ui/change_floats.gd` (`_settle`). Drawing only, on each peer by itself: nothing is sent and no number of the game moves.
