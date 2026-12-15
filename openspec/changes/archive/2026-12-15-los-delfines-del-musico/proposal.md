# Proposal: los-delfines-del-musico

## Why

`TASKS.md`, under the dolphins route: "the Músico draws the pod closer; the pod drives El Tigre off". Both rules come from `docs/` and neither is built: the Músico has nothing to do with the pod, and a party that rides the dolphins out of island 5 still meets the tiger's pass if she heard the launch.

## What changes

- `RouteData.board_radius_bonus` (background id to extra tiles) and `RouteLauncher.board_radius_px(route, party)`: a living player of a named background in the party widens the boarding radius; the largest bonus counts. Every boarding reader (riders, who stays, companions boarding) uses it. `dolphins.tres`: the Músico adds 4 tiles (6 to 10).
- `Crossing.launch`: a route no shark follows (`shark_multiplier` 0: the dolphins) carries no tiger pass, even when she heard the launch.

## Capabilities

### Modified
- `escape-routes`: "The Músico draws the dolphins closer", "The pod keeps el tigre off".

## Impact

`scripts/data/route_data.gd`, `scripts/routes/route_launcher.gd`, `route_stay.gd`, `scripts/npc/companion_keeper.gd`, `scenes/crossing/crossing.gd`, `resources/routes/dolphins.tres`.
