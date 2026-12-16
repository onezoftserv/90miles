## Why

The crossing spec has said since `crossing-gameplay` that "the Gulf Stream SHALL push the vessel east at 1 tile/s on mid and far crossings", and its "Coast drift" requirement still says those crossings "are not built yet". Today only the final crossing (the Strait, `el-estrecho`) and the routes that ride a current of their own (the tarp sail, the Gulf Stream route, the board) ever drift: a raft leaving island 3, 4 or 5 sails dead straight. `TASKS.md` keeps the line "Drift: the Stream on mid and far crossings once distance bands exist", and distance bands exist now: every chain carries one (`ChainData.distance_band`: the reef, the mangrove, the rocky key and the lighthouse key mid, the storm key and the shipwreck far, the final bar final), and the island keeper answers it for the island the party is on (`IslandTravel.distance_band`, `el-canal-68`). Building it makes the middle of the journey the open sea the design describes: someone has to stay aboard and hold the course, a navigator is worth carrying before the last night, and a party all in the water is carried off.

## What Changes

- **The Stream on mid and far crossings.** On a crossing that leaves an island of the mid or far band (its chain's distance band, data: islands 3, 4 and 5 of the shipped journey), every peer gives a vessel with less current of its own the Gulf Stream's push, 1 tile a second east (data), from what it already knows (the session's island keeper, as conditions ask it). The built drift rules apply unchanged: the whole push with nobody aboard, a quarter of it while anyone aboard steers, none while a navigator is aboard (a Maestro, Navegación 2, or the compass and the charts carried together), and the route's own drift factor (data, 1 on every route the Stream reaches today). Swimmers' routes keep their own (the binocular swim, the dolphins), and a route with as much current of its own or more keeps its own (the Gulf Stream route, the tarp sail, the board). A drawn island is the coast and never drifts (the sandbar, the coast cay, the secret cay); the final crossing keeps the Strait's own current and Caridad's beam.
- **The overshoot is the built one.** A crossing whose offset reaches the 40-tile line is carried past the island as "Riding a current" already says: every living rider loses 30 energy, they land on the island they chose, and the vessel is never beached. The landing reads the overshoot from the route's line and the result's offset, not from the route's own current, so a raft the Stream carried past is lost like a sail's (`CrossingDrift.result_overshot`). The old "skips to a harder chain" is dropped (design D3): the journey stays six islands whose forks the party picks.
- **The HUD names it.** A crossing in the Stream opens with one line, «¡La corriente del Golfo tira pa'l este! Alguien arriba aguantando el rumbo.» / "The Gulf Stream pulls east! Someone stay aboard and hold the course.", then the built drift gauge and its warning near the line (`deriva-a-la-vista`) show it as on every drifting route.
- **The run bot** needs no new rule: it steers from aboard and climbs back when it falls in. The bands measure the change.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `crossing`: "Steering and current" (the push on mid and far crossings is the Stream given to a vessel with less current of its own; the overshoot is "Riding a current"'s, not a chain skip), "Coast drift" (mid and far crossings are built; a drawn island is the coast), and a new requirement "The Gulf Stream on mid and far crossings" beside "The Gulf Stream on the final crossing".

## Impact

- Code: `scenes/crossing/crossing.gd` (enter the Stream beside the Strait, once the plan is known, on every peer), `scripts/crossing/crossing_drift.gd` (`with_current`, the route copy with a given push that the Strait and the Stream share; `result_overshot` read from the line), `scripts/crossing/estrecho_pass.gd` (`strait_route` through `with_current`), `scripts/crossing/drift_tuning.gd` and `resources/drift_tuning.tres` (the Stream's push and bands), `scripts/crossing/crossing_text.gd` and `resources/crossing_text.tres` (the opening line and how long it shows), `scenes/crossing/crossing_hud.gd` (the line).
- Tests: a unit suite, a 1-player shell crossing from a mid island (with the overshoot's landing) and a host-and-client crossing; existing crossing tests that leave a generated mid or far island may now see drift.
- Docs: `docs/GAME_DESIGN.md` §8 (the overshoot), `TASKS.md`.
- Balance: every mid and far crossing can now drift; bands measured on the shipped journey against this change's base.
