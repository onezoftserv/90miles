# Design: tarp-sail

## Shape

The cheapest honest shape: the sail is already a fitting, so the route is the raft launched with it in the right wind. What is new is the wind, the hand-over from the raft's launch to its variant, and drift with its overshoot, which the Gulf Stream reuses.

## Decisions

1. Decided: **the trade wind follows every squall and is never rolled**, because the phase roll has one state (calm) and adding a rolled one changes the weather of every seeded run and test, while "after the storm the wind stays up" is true to the place and gives the sail a clear, telegraphed window (the squall's horizon line is the forecast). 180 s (six in-game hours), then calm.
2. Decided: **the route is a variant of the raft, not a new structure**, because the vela is already a raft fitting with its own rules at sea; a second launch prompt on the same raft would ask the player to pick the obviously better option. `IslandRoutes.launch_route` hands over only from the route named as its structure's recipe (the raft), only to an offered, discovered route whose requirements hold, first in offer order, so `start_for(peer, &"tarp_sail")` asked directly still works and the raft never loops back.
3. Decided: **the fitting is a condition kind** (`STRUCTURE_FITTED`, `ref_id` the fitting recipe), appended at the end of the enum so stored kinds keep their numbers, because the requirement belongs in data like `STRUCTURE_BUILT`.
4. Decided: **found by feeling the brisa** (`discover_conditions` WEATHER_IS brisa), because the route needs nothing else to be seen.
5. Decided: **shorter plan (45–60 s) and the sail's ×1.25 on top**, because "faster" must show against a raft that already carries the sail in calm (vela-de-lona keeps working there: the furl job and the rip are its own rules).
6. Decided: **drift is a route's current, not the distance band**, because every crossing is still a coast crossing (`DistanceBand.COAST` in `game_shell.gd`), so a band rule would never fire; a route that rides a wind or a current carries `current_tiles_per_s`. Coast routes keep 0, so "Coast drift" holds for them.
7. Decided: **steering is being aboard** (×0.25), as "Steering and current" already says, and a navigator aboard cancels the push (×0), because that rule exists in the crossing spec and costs a lone rider nothing but staying on the raft.
8. Decided: **the wrong wind is the squall's**: a set sail from a squall's warning to the end of its blow is pushed ×3 and no steering or navigator holds it, because the trade wind is required at launch (spec "Weather gating"), so the only wind that can turn on a sailor at sea is the squall the crossing already warns; furling (the vela's job) is the answer, so the warning gets a second reason.
9. Decided: **overshoot loses the vessel and costs 30 energy, and the party still lands on the next island**, because the journey is one line of islands (`journey.tres`) with no harder chain to skip to, and skipping an island forward would reward the drift. Losing the raft (the next island's site is empty) is a real cost a solo player recovers from by rebuilding.
10. Decided: **drift steps on real time, not the sailed clock**, so a faster sail does not drift less per second of play.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **Brogue CE**, `src/brogue/Items.c`, `updateFloorItems`: items on deep water (`T_MOVES_ITEMS`) drift one cell at a time. Borrowed: water that moves what is on it without anyone acting. Rejected: random direction; ours always pushes east, like the Stream.
- **DCSS**, `crawl-ref/source/dgn-shoals.cc`, `_shoals_run_tide`: a slow global sea state that changes what is passable over time. Borrowed: a weather window (the brisa) that opens and closes on its own clock. Rejected: tides as such (we already have them, `mareas`).
- **Shattered Pixel Dungeon**: no sailing or wind; `levels/traps/` push effects were looked at and not used (a push is one event, our drift is a rate).
- **Don't Starve Together**, wiki pages *Mast* (a sail pushes steadily, raising and lowering is timed), *Anchor* (lowering stops drift, an open sail still creeps), *Steering Wheel*. Borrowed: steady sail push and the furl as the stop. Rejected: DST's lack of wind and its multi-mast stacking; our sail needs the right wind and the wrong one drives you off course.

## Risks

- The brisa only follows squalls: a run without a squall on an island never offers the sail. The squall pressure guarantees one before long, and the raft stays.
- Heat ×1 during the brisa makes the post-squall hours a little kinder.
