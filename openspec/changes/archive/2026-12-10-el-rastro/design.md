# Design: el-rastro

## Decisions

1. **The keeper is the creature spawner's.** `CreatureSpawner.setup` runs on every peer and adds `Trails` to the session, so the island scene and the generator are not edited and the node goes with the island's other furniture on travel. The host's world (for the ends) comes from the same spawner.
2. **Planned from distances the layout already answers.** A start at least 6 walked tiles from the landing, an end at marks x 4 walked tiles from it (`IslandLayout.walk_distances_from`), the way between them from the creatures' dry grid (`AStarGrid2D`), marks at even steps of that way. A cache trail is planned backwards from the cache. Up to 12 tries, then the island has no trail.
3. **State is three numbers.** `revealed`, `finished`, `washed`, sent to the clients with a player in the run on each change and to a joiner after its island loads (the buried caches' pattern). Solo sends nothing.
4. **Ends reuse what exists.** The catch is a creature through the session's spawner; the ambush is `Stir.call_out`, `send_home` and `collect` (noisy-nests); the cache is the buried cache itself.
5. **The keeper names no class that loads the island.** It reads the caches by node name and keeps its own copy of the host id: naming `BuriedCaches` or `CoopSession` constants there closed a loading ring through the island's preloaded scenes.
6. **The hutía is data plus one generic brain.** Sight, speed, leash, cower time, catch hold, loot and the tool kind are in its file; `PassiveFlee` names no creature. `CreatureData.interact_tool_kind` lets a creature's interaction take a tool verb row (`tool_verbs.tres`: kind `catch`, capability TRAP).

## Reference games

`reference/` is not cloned in the container this was built in, so the roguelike names below are from knowledge of those code bases and were not re-read here; check them against `./tools/clone_references.sh` before relying on a detail. No code, data, numbers or text was copied from any of them, and nothing was taken from Don't Starve Together but the ideas, described in our own words.

- **Don't Starve Together** (wiki pages *Suspicious Dirt Pile*, *Animal Track*, *Koalefant*, *Ewecus*, *Varg*; `docs/REFERENCE_DST.md`). A pile of dirt starts a hunt: each track found shows the next, and the last one ends at a prize animal or, sometimes, at something that hunts you. **Borrowed**: the chain of tracks revealed one at a time and the uncertain end. **Changed**: ours is a daytime thing a squall washes away, is rolled per island and not on a timer, never needs a weapon, and the marks themselves hint at the end. **Rejected**: the hunt restarting for ever, and the prize as a fight.
- **Don't Starve Together** (wiki pages *Rabbit*, *Trap*). A small animal that bolts for safety when approached and is taken with a trap. **Borrowed**: shy prey and a tool that makes the catch certain. **Changed**: ours tires and cowers, and crouching defeats its sight.
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`: the `Fleeing` state; `actors/mobs/npcs/RatKing` is not this). **Borrowed**: fleeing as a state with a way out of it. **Rejected**: fleeing mobs that turn and fight when cornered.
- **Brogue CE** (`Monsters.c`: `MA_AVOID_CORRIDORS`, the "flees near death" and `MONST_FLEES_NEAR_DEATH` behaviour, monkeys that steal and run). **Borrowed**: a runner that is caught by cutting it off. **Rejected**: nothing else.
- **DCSS** (`mon-behv.cc`: `BEH_FLEE`, `BEH_CORNERED`). **Borrowed**: cornered as its own state. **Rejected**: cornered monsters attacking.

## Risks

- A hutía is 40 hunger for a short walk. It is on at most 3 islands in 7 (trail chance 0.75 x catch weight), once each. The run bot does not follow trails, so its balance run is unchanged.
