## Why

An island with a way off in sight and a fork ahead has two things to tell as the player lands. The first, "Behind the beach there's a stranded almendrón. The parts are under the chassis and scattered over the cay.", went up while the screen was still black; three seconds later "The way splits up ahead" was written over it. The hint is said once an island, so the player never read that the car can be made to float. Seen on the fourth island of a whole run in Spanish.

## What Changes

- What takes several pages to say on the notice row waits its turn there, whoever says it: the way off, then the fork.
- A page's time is the row's own, so nothing of it runs in the dark.
- A danger still goes over a hint at once. A hint that nobody had time to read is then said again, once.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `inventory-hud`: one more requirement for the notice row.
- `escape-routes`: a found route's hint waits for what the row is saying.

## Impact

New `notice_pages.gd`, a child of the notice row. `route_words.gd` and `rumbo_words.gd` lose their own queues and clocks. Each player's own screen: nothing is sent and no rule changes.
