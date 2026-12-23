# aguanta-abajo

## Why
The far islands were played by hand. In the freighter's flooded engine room a player swam over the outboard, pressed the button that dives, went down and came up, and nothing was said: a dive counts only after three seconds of holding, and the game told nobody that a dive was wanted there, which button it is, or that they had come up too soon. The same goes for a yacht's shut hatch and the outboard in the reef's hole.

## What Changes
- Whoever swims over something that waits for a dive is told so, with the button to hold on the device in use, until a dive has worked on that island.
- Whoever comes up before it gave is told that they came up too soon, and to hold until it gives.

## Capabilities
### Modified Capabilities
- `island-generation`: the dive says how it is done.

## Impact
`dive_watch.gd`, `hud_text.tres`. Words on each player's own screen; how long a dive takes and what it raises do not change.
