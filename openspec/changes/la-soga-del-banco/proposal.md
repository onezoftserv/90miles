# la-soga-del-banco: a raft that falls apart on the last bar can be built again

## Why
The novice drop (docs/reviews/2026-12-22-play-again-review.md) turned up a run that nothing could save. The final bar has driftwood and no rope, no palm and no water, so a party that lands there with no raft finds someone else's on the site (`ChainData.raftless_kit`, las-noventa-millas). A raft that lands whole and is worn to 0 by the landing got its salvage instead (los-restos): 2 inner tubes, 3 driftwood and 1 rope of the 3 a raft asks. The other two ropes are nowhere on the bar. The player stood at the site until thirst or the tide took them. Swimming in with nothing was better than arriving on a raft.

## What Changes
- When the landing takes the raft apart, the island's kit tops the salvage up, each item to the larger of the two. Only the final bar has a kit, so every other island leaves the salvage alone.
- The run bot: the last tide's clock runs for it; it leaves a corner unexplored when it cannot get there (it stepped to and fro for five minutes until it died of thirst); and with every block walked it looks at the ground that never came into sight.

## Impact
- `scripts/levels/island_travel.gd` (one call), `tests/helpers/run_bot.gd`.
- Spec: island-generation, "A kit for a landing with no raft".
- With exactly 1 player the same holds, and it is the case the tests play.
- No number changes.
