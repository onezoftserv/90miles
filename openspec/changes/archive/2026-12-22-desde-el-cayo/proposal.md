# desde-el-cayo: somebody to meet from the second crossing on

## Why

The rule (`crossing`, "Encounters at sea") says a castaway, a tangled turtle, a dolphin pod or another raft may drift by on any crossing left from the coast cay or later. In the game nobody was ever met before the third. The encounters asked for ramp stage 1, and the ramp counts from island 3: the sandbar and the coast cay are both stage 0. By the odds in their files somebody is dealt to two of those second crossings in five, and is met on one in five once the coast guard's cutter has cleared its share of the crossing. In the run bot's logs 98 in 100 met nobody (counted on 2026-12-22 by the thread that plans v2).

A run that ends on the third island has sailed two crossings and met nobody on either.

## What Changes

- An encounter says from which island of the journey on it may be met (`from_island`, 2: the coast cay), in place of a ramp stage. The first crossing still meets nobody: it teaches the raft.
- No chance changes. The ramp's step for each stage stays.

## Capabilities

### Modified Requirements

- `crossing`: "Encounters at sea".

## Impact

- `scripts/crossing/encounter_tuning.gd`, `crossing_plan.gd`, `scenes/crossing/crossing.gd`, the four `resources/encounter_*.tres`.
- Nothing else in a plan moves: the dice of an encounter that could not come were rolled all the same.
