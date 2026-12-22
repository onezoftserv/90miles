# Proposal

## Why

Measured with `perf_probe` on 2026-12-22: at night, with four players on the biggest reef, a frame took 26 ms, under 60 a second, and creatures were 12 ms of it. Every land crab went over every loose thing on the island each tick to find the nearest food, and gathered the lit fires again for each piece of food. Every picúa looked each loose thing up in the catalog before asking whether it was near, day and night.

## What Changes

No creature chooses anything else: the tests compare each choice with a look at every thing on the ground, and seeded bot runs play out as before.

- The food on the ground is read once a tick for all the creatures that ask, and again when a pick-up comes or goes.
- The land crab and the raid crab gather the fires once a search and ask the costly questions only of food nearer than the best so far; so does a picúa for its decoy.
- `perf_probe`: `--hour` now moves the sky's clock (it did nothing before), and a stop `crossing` times the sea.

## Capabilities

### Modified Capabilities

- `creatures-ai`: what a creature's search of the ground may cost.

## Impact

`scripts/ai/creature_world.gd`, `night_thief.gd`, `night_raid.gd`, `pack_swarm.gd`; `tests/manual/perf_probe.gd`; tests in `test_cangrejos_ligeros.gd`.
