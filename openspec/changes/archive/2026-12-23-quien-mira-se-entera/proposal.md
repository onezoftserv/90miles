## Why

A dead player's HUD hides their bag, and the notice row lived inside it. So whoever watched a friend read nothing of what the friend read: not that the crabs were coming, not that the guard had seen the raft, not that somebody's line had dropped. They are the one with nothing to do but help, and an ánima's three keys (point, warn, nudge) need that news.

## What Changes

- The notices stay on screen while a player watches a teammate, dead or waiting on the shore, over the window with the ánima's keys.
- What the item in the dead player's bag would do is not said meanwhile.
- Solo, nothing changes: a solo death goes to the summary, and the row goes with the bag as it did.

## Impact

- Spec: `ui-shell`.
- Code: `run_hud.gd` (holds the row beside the bag), `inventory_strip.gd` (when it shows), `anima_control.gd` (the row stands over its window).
- Drawing only: each player's own screen decides, and nothing new is sent.
