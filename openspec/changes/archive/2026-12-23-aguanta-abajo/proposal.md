# aguanta-abajo

## Why
The far islands were played by hand. In the freighter's flooded engine room a player swam over the outboard, pressed the button that dives, went down and came up, and nothing was said: a dive counts only after three seconds of holding, and the game told nobody that a dive was wanted there, which button it is, or that they had come up too soon. The same goes for a yacht's shut hatch and the outboard in the reef's hole.

## What Changes
- Whoever swims over something that waits for a dive is told so, with the button to hold (or to press once, where one press keeps them down) on the device in use, until a dive has worked on that island.
- Whoever comes up before it gave is told that they came up too soon, and to hold until it gives; whose air ran out, to go down again right over it; and who has no strength left for a dive, to float first.
- A hold tapped twice within four seconds (talking to somebody looks like one press) says to hold, however many rings the player has filled. With a fish on the stern line it says when to ease too.
- "Swimming tires" is said on the first swim off an island more than three tiles from anything to stand on, land or shallows: it speaks of being "out here", and it was said a step from the beach and in the ship's flooded room.

## Capabilities
### Modified Capabilities
- `island-generation`: the dive says how it is done.
- `inventory-hud`: a hold tapped twice, and a tap with a fish on.
- `ui-shell`: when the first swim is spoken of.

## Impact
`dive_watch.gd`, `interact_prompt.gd`, `meter_voices.gd`, `run_hud.gd`, `hud_text.tres`. Words on each player's own screen; how long a dive takes and what it raises do not change.
