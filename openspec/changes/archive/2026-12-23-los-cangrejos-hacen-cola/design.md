## What was wrong

`ThreatTuning.thief_bites` caps what one crab gives (3 pinches), and its note does the sum for "the 6 crabs of a beach". `CreatureSpawner` puts 6 on each beach of 8 cells or more. An island's dressing cuts its sand into several, and the twin bars and the coast cay have several as drawn. `NightThief._nearest_stash` then sends them all to the same food. `pack_call_max` says a pinch brings two more, but every crab next to a player pinched on its own account, called or not.

## Reference games

- **Shattered Pixel Dungeon** (`actors/mobs/Swarm.java`, `Thief.java`), **Brogue CE** (`Monsters.c`, `Combat.c`) and **DCSS** (`mon-act.cc`): on a grid each attacker needs a cell of its own next to the player, so a wall or a corridor is the answer to a crowd. Borrowed: only so many fit. We have no grid for bodies, so the places are counted instead.
- **Thieves** in the same games (Brogue's `MA_HIT_STEAL_FLEE`, SPD's `Thief` going to `FLEEING`) hit, take and leave. Borrowed already: after its last pinch a crab runs off. It now also gives its place to the next.
- **Don't Starve Together** (wiki, "Hound", "Mobs"): a wave grows with the days and is announced, and one struck calls the others near it. Borrowed already, in the pack call. Rejected: a crowd with no limit, because our crabs come on the first night, with no warning, to somebody who was told to wait there.

## Decisions

1. **Turns and a total, not fewer crabs.** Six a beach is what makes a night look like one and what takes the food. What was wrong is only that all of them fit round one pair of ankles.
2. **As many places as a pack: `pack_call_max` + 1.** The number is there already and says the same thing: how many are in a fight. No new number for it.
3. **The total is a beach's worth,** 6 × 3 = 18 pinches, so the promise holds on every island and nothing changes where there is one beach. It is counted on the island and not on the crabs (`CreatureWorld.thief_pinches`), so one that is killed or sent off by a fire takes nothing out of it, and it starts again at dawn. The first version added up the crabs still alive: with 10 health left, killing one that had pinched gave its three pinches to the others.
4. **A crab without a place goes for the food.** It may come back to pinch if it is still beside the player when a place is free. One already after the player keeps after them.
5. **Per player, not per party.** Each of two friends has their own three crabs and their own total.
6. **The raid's crabs are left alone:** their wave is counted by player, announced, and small.

## What it does to the numbers

The careful player alone lands the same 35 of 40 seeds with it and without it (tasks.md): whoever keeps out of the crabs' way meets no difference. It is safer for whoever stands still, on the islands with more than one beach.

## Solo

Every test is one player offline but one, which puts two on the same beach to see that they are counted apart.
