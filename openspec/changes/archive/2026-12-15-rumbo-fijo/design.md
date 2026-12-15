# Design: rumbo-fijo

## Context

`DriftTrap._drift` turned the heading by `sin(clock * 0.37 + id % 97)`, with `id` the creature's engine object id. Object ids are handed out in creation order across the whole process, so the 96 possible paces of one jelly changed with every object made before it: a new test helper, a trace line's objects, a HUD node, an earlier test in the same file. The run bot's seed 20 played 2,225 game s (passing) in a traced replay and 2,569 (failing, health 0 on island 6) in `test_run_bot.gd`, on the same code. Every other `get_instance_id()` in `game/` is used as an identity key (a set or a map entry), whose value never changes behaviour.

## Decisions

- **The spawn name, hashed.** The session names creatures `Creature<serial>` in spawn order, which the run seed fixes; `absi(String(name).hash()) % 97` keeps 97 paces and the same spread. No new state, nothing sent to clients (the brain runs on the host only).
- **A rule, not a sweep.** The other id uses are keys, so nothing else changes now; the requirement keeps it that way.
- **No re-pin.** Seed 20 wins again with every band of `test_run_bot.gd` once the run is deterministic, so the seed stays.

## Reference games

- Brogue CE, `Rogue.h` `RNG_SUBSTANTIVE` and `RNG_COSMETIC` (with `assureCosmeticRNG`): only the substantive stream may change the game, so a seed replays; borrowed: nothing outside the seed may steer play.
- DCSS, `random.h` `rng::subgenerator`: a scoped generator keeps one system's draws from disturbing another's; borrowed: a creature's wander depends on its own spawn, not on the rest of the process.
- Shattered Pixel Dungeon, `SPD-classes/.../utils/Random.java` `Random.pushGenerator(long seed)`: a level's generation runs on its own seeded generator; borrowed: per-thing determinism from the seed.
- Don't Starve Together, wiki page "World Generation": a world seed reproduces the map but not the creatures' play; rejected as a model here, because the run bot and its CI check need the whole run to replay.

## Risks

- Every seed's run changes once (the paces move); the run bot's tables are re-measured on the next table pass.
