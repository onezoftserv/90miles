## Context

`RunBot._evade` runs before anything else the bot does on land. It looks for whatever hurts within a radius, steps away from the nearest and gives up its step for it. For a crab that is right: it comes after the player. `PassiveFlee` at `State.BAY` does not move: it holds the bay while it notices anyone (five tiles), winds up only within `attack_range_tiles` and goes back to fleeing when a step opens.

## Goals / Non-Goals

**Goals:** no iguana out of its bite's reach can hold a run up, and none at all once the raft is about to launch; the bot still backs off from the open jaws.

**Non-Goals:** no hunting of iguanas by the bot, no change to the iguana, none to how the bot treats crabs, and none to how near a boa, an urchin field or a ray it steps back.

## Decisions

1. **The radius is the bite's.** `attack_range_tiles` of the creature's own data and a margin of 0.2 tiles. A second prey with a longer bite needs no new number here.
2. **Beside a raft that can go, it goes.** With no squall about and no boat that sees it, the launch is not given up for an animal at bay. The hold is one second, so one bite fits in it, 8 of health, and it does not cut the hold short. While the raft cannot go (a boat in sight, a squall coming) it steps back as before, for that wait is long.
3. **Round a boa, not through it.** The cells within the 2.2 tiles at which the bot steps away from it cost six times as much on both walking grids once it has risen, as a ray's cost four in the water. Not off the grids, as a scorpion's stone is: in a mangrove the crocodile's place may be the only way.
4. **Ten seconds of stepping back, and what it guards is left.** Counted only while the bot steps back from an animal that keeps to its place, so about half a minute goes by. Crabs do not count: they move on. The raft and its site are never left, for without them there is no run.

Reference games:
- Shattered Pixel Dungeon: `Mob.Fleeing` calls `nowhereToRun` (`actors/mobs/Mob.java`) and the animal turns to fight where it stands. The iguana already has that; what the bot had to learn is the other half, that it does not follow.
- Brogue CE: "attack the player if cornered" (`src/brogue/Monsters.c`) hits only whoever is beside it. Borrowed: the danger of a cornered animal is one step wide. Its travel map gives a cell to keep off a higher cost and goes round it (`populateCreatureCostMap`, `src/brogue/Movement.c`): the same idea for the boa.
- DCSS: `i_feel_safe` (`crawl-ref/source/nearby-danger.cc`) stops automatic travel while a threat is near. Rejected: a threat that never leaves would stop it for good, which is the fault mended here.
- Don't Starve Together (wiki pages "Koalefant" and "Boats"): an animal that defends itself is left alone by walking round it, and nobody stays ashore for one. Borrowed as the way a person plays it.

## Risks / Trade-offs

- Tables made before this read a little low. Measured on 2026-12-27, careful bot, one player, seeds 1 to 40, the same tree (main 27c6a8b6 with `nadie-va-solo`): 26 of 40 land with the bot as it was, 29 with both mends. Nine runs change: seeds 12, 18 and 40 go from lost to won, and none from won to lost. The iguana's mend acted in one of the forty (seed 14, which lands sooner), the boa's in eight. An iguana cornered within its bite's reach of the raft's site or of its work point still keeps the bot from building or mending for as long as it stays there: standing its ground would cost it the run. The run that showed it (seed 8812) had both.
- `test_run_bot.gd` plays one fixed seed, and the bot now loses it: it is pinned again, as that file's notes say how.
