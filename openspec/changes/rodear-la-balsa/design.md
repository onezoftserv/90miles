# Design: rodear-la-balsa

## The way round

`NightRaid._compute` shuts the cells it may not enter on the path grid, plans, and opens them again. The grid is shared by every creature on dry ground, so the cells are shut only for the length of the call. The reach is half a tile more than the rule's distance, because a step from one cell to the next cuts the corner.

If that finds no way, the straight one is planned instead. The crab then stops at the edge of the light with its quarry behind it, which is what the counters of the raid promise.

A way is planned as often as before (when the goal's cell changes or a step is refused), so the cost is a few dozen cells a plan and nothing a tick.

## Digging in

A crab can still be shut in: rafts and fires can be put down round it. Going home, 8 seconds without a step is the end of it: it is `gone`, the director removes it as if it were home, and food it carries goes with it as it does at the nest.

Rejected: letting a crab going home walk through the raft's circle or the light. The spec promises that it never does.

## The reference games

Read in `reference/` and on the community wiki, ideas only.

- **Brogue CE**: `populateCreatureCostMap` asks `monsterAvoids` (`Monsters.c`) and so puts what a monster will not step on into the cost map the way is planned with, not only into the check of the next step. Borrowed: the forbidden cells are part of the plan.
- **Shattered Pixel Dungeon**: `Mob.getCloser` and `Dungeon.findPassable` plan with the cells the creature may pass, and give a mob that cannot get closer another turn. Rejected: waiting, which is the fault this change removes.
- **DCSS**: `mon-pathfind.cc` `monster_pathfind::traversable` asks the monster's own rules while it plans. The same idea.
- **Don't Starve Together** (wiki: Hound/DST, and our notes in `docs/REFERENCE_DST.md`): a wave comes for the players with no call home that we found described. Nothing to borrow: here a raid is called home and must end, since the next night counts on it.

## Solo

Solo is where it was found. Both tests run with exactly one player, offline.
