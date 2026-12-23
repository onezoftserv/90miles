## Why

Playing as somebody on their tenth run (2026-12-22), the first two cays take the same seven to nine minutes whatever the player knows. The raft can be ready by noon, and the guard still sees every launch until night. The one way out by day is somebody else's signal fire, which one stay in five brings. The player's own smoke or noise lands the same three soldiers on the same beach, and changes nothing at sea: knowing how the guard thinks is worth nothing.

## What Changes

- While a squad is ashore for the players' own smoke or noise and has spotted nobody, no boat sees a launch more than 12 tiles from that smoke or noise.
- It ends when the squad is back aboard, or when anybody is spotted.
- The notice row says when it starts, when it ends, why it ended, and, with a built raft too near the fire, that it is too near.
- The patrol boat's page in the album gives the hint.

## Capabilities

### Modified Capabilities

- `guardacostas-stealth`: the guard drawn by your own fire.

## Impact

`patrol_route.gd` (one synced cell on the boat), `launch_sight.gd`, `patrol_data.gd` and `patrol_boat.tres` (the distance), `lure_watch.gd` (the lines), `hud_text.tres`. The launch prompt, the objective row, lying down until dark and the stay clock already read `LaunchSight`, so they follow.
