## Context

`RunBot._evade` runs before anything else the bot does on land. It looks for whatever hurts within a radius, steps away from the nearest and gives up its step for it. For a crab that is right: it comes after the player. `PassiveFlee` at `State.BAY` does not move: it holds the bay while it notices anyone (five tiles), winds up only within `attack_range_tiles` and goes back to fleeing when a step opens.

## Goals / Non-Goals

**Goals:** a cornered iguana cannot hold a run up; the bot still backs off from the open jaws.

**Non-Goals:** no hunting of iguanas by the bot, no change to the iguana, no change to how the bot treats crabs, boas, urchins or rays.

## Decisions

1. **The radius is the bite's.** `attack_range_tiles` of the creature's own data and a margin of 0.2 tiles. A second prey with a longer bite needs no new number here.
2. **Beside a raft that can go, it goes.** With no squall about and no boat that sees it, the launch is not given up for an animal at bay. The hold is one second, so one bite fits in it, 8 of health, and it does not cut the hold short. While the raft cannot go (a boat in sight, a squall coming) it steps back as before, for that wait is long.
3. **No limit on how long the bot may step away.** A general "tired of dodging" rule would hide the next fault like this one. What was wrong was the radius.

Reference games:
- Shattered Pixel Dungeon: `Mob.Fleeing` calls `nowhereToRun` (`actors/mobs/Mob.java`) and the animal turns to fight where it stands. The iguana already has that; what the bot had to learn is the other half, that it does not follow.
- Brogue CE: "attack the player if cornered" (`src/brogue/Monsters.c`) hits only whoever is beside it. Borrowed: the danger of a cornered animal is one step wide.
- DCSS: `i_feel_safe` (`crawl-ref/source/nearby-danger.cc`) stops automatic travel while a threat is near. Rejected: a threat that never leaves would stop it for good, which is the fault mended here.
- Don't Starve Together (wiki pages "Koalefant" and "Boats"): an animal that defends itself is left alone by walking round it, and nobody stays ashore for one. Borrowed as the way a person plays it.

## Risks / Trade-offs

- Tables made before this read too low for whoever steps away from animals (all but the idle bot). The same seeds are played with the old rule and the new one, and the result is written down with the change.
