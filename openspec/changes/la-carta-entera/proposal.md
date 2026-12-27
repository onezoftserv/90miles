## Why

Found on a whole run of two, in English with large letters, looking for words over words (seed 9861): somebody had just dug up the time capsule, and its letter was up under the clock. A friend under it said "Thanks, asere!", the player was saying a long line that stood below them, and a companion called out "You're not requesting anything, you built it!". The space between the letter and the bubble was three pixels too low for that window. A call looks for a free height straight over or under whoever says it; it found none, and lay for almost two seconds on the last row of the letter. There was a clear place a step to the right.

A run of four in large letters showed the same for whoever calls from off the picture (seed 9874): their one place is at the top in the middle, pushed down under whatever is there. With the goal, a companion's bubble and the player's own words one under the other, that was the foot of the picture, and "The guards! The vote's postponed!" lay under "Driftwood · [G] Give: Balsero" for almost two seconds, with half the sea free beside it.

In the first picture three lines floated over the player with no room for them, "-1 Knife", "+9 Hunger" and "+10 Energy", and the second and the third were written on the first. One's own changes are written with room or without, but with none they all started from the same spot over the head.

## What Changes

- A call with no height free over or under its speaker stands beside what is in the way, at the nearest place a tail's length off it that is clear of the HUD's windows, the bubbles, the prompt and the other calls. Only with no such place does it cover anything. The same goes for whoever calls from off the picture, or at sea.
- A line that floats over the player with no room for it still keeps off the lines that are up already: each has its own row, over the others, or under them at the top of the picture.

## Capabilities

### Modified Capabilities

- `guardacostas-stealth`: "Call windows".
- `survival-meters`: "Change floats over the body".

## Impact

`game/scenes/ui/call_windows.gd` (`place_off`, `place_far`, `place_under`) and `game/scenes/ui/change_floats.gd` (`_settle`). Drawing only, on each peer by itself: nothing is sent and no number of the game moves.
