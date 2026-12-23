## Why

After `computadora-humilde` the last reef at night, hosting four on two slow cores of a Windows laptop, ran at 28 pictures a second. The 63 creatures were still the heaviest part, half of it some 45 crabs: each one, every step, asked the ground under every piece of food on the island before asking how far that food was, and each creature went over who is at sea when nobody was.

## What Changes

- **A crab asks how far first** and the rest only of food nearer than the best so far; a picúa likewise. What they choose does not change.
- **With no crossing anywhere, nobody is asked whether they ride one.**
- **A creature's warning is drawn again only while there is one**, and its state is read again only when it changes.
- Same scene, same cores: 37 to 39 pictures a second (two runs) instead of 28; alone there, 64 instead of 49. In `perf_probe` every kind of creature spends the same number of steps in each state as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: added "Many creatures ask cheaply and choose the same".

## Impact

- `scripts/ai/{night_thief,pack_swarm,creature_world}.gd`, `scenes/creatures/creature_tell.gd`, `scenes/crossing/crossing.gd`.
- Tests: `tests/unit/test_noche_con_cuatro.gd`, and `test_cangrejos_ligeros.gd` as it was.
