## Why

The whole-run review (`docs/reviews/2026-12-22-whole-run-review.md`, finding 1) measured 16 careful solo runs: 36% of the play time is spent beside a raft that is ready to go. On island 2 it is about six minutes at a time, because every patrol boat sees a launch by day. There is nothing to decide in it, and no way to let it pass.

## What Changes

- With the raft built and a boat watching, the rest button in shade means "Esperar la noche": the player lies down and, once everyone alive on the island rests, time runs 6 times faster until dark.
- It ends by itself at nightfall or as soon as a launch may go (squall, fog), and on anything that wakes a sleeper. Thirst wakes the player at 20, before it hurts.
- The siesta counts as resting too, so a siesta also passes in seconds when everyone rests, and it rolls into the wait.
- A hint beside the ready raft says where to wait.
- **Solo:** one player is the whole party, offline.

## Impact

`RestKeeper` (one more state), `Objective` (a public reading of the rule it already had), `rest_tuning.tres`, `hud_text.tres`. No balance change: every clock and every meter runs through the same seconds.

## Capabilities

### New Capabilities

### Modified Capabilities
- `survival-meters`: waiting for the dark; the siesta.
- `weather-daynight`: who counts as asleep.
- `ui-shell`: the title, the count and the hints.
- `coop-networking`: the wait on every peer.
