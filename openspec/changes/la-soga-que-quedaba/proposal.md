# la-soga-que-quedaba: a raft that lands nearly broken on the last bar can be mended there

## Why
A careful bot run (seed 30, third seas) landed on the final bar with its raft at 10 of 100. A launch refuses a raft under 30, the goal row and the raft's prompt both say to mend it, and a mend takes a rope. The final bar has six pieces of driftwood and no rope. The player can only wait until the tide takes the bar, and leaves on a raft at 10 that comes apart on the way. A raft worn to nothing by the same landing is better off: `la-soga-del-banco` gives that player a whole raft's materials.

## What Changes
- When the raft lands on the final bar standing but too loose to launch, one rope comes ashore beside it. With one of the bar's sticks that is one mend (+35), which always takes it past the refusal line.
- A raft that can launch finds nothing: whatever you didn't bring, you still won't find there.

## Impact
- `ChainData.loose_raft_kit` (new, filled only on the final bar), `SandbarIsland.lay_loose_raft_kit`, one call in `IslandTravel._load`.
- Spec: island-generation, new requirement "A rope for a raft too loose to leave".
- With exactly 1 player, offline, it is the same rule, and the case the tests play.
- Seen in 1 of 10 traced landings on the bar, all of them from lost runs, so the effect on win rates is small and upward. Told to whoever holds the difficulty.
