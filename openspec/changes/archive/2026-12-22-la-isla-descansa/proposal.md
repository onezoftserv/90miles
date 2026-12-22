# Proposal

## Why

Once the raft sails, the island behind it stays loaded until the crossing ends, and its creatures went on thinking, looking for players and drawing themselves with nobody there to meet. Measured with `perf_probe` on 2026-12-22 (reef 5 at night, four players), that was about 4 ms of a 12 ms frame at sea.

## What Changes

- While everybody alive is at sea, the host stops the creatures of the island left behind where they are. The crossing's own creatures and the patrol go on.
- One player on the island (a split party, a player who joins under way) and they go on from where they stopped.
- Nothing a player can see or meet changes: 8 seeded bot runs play out exactly as before.

## Capabilities

### Modified Capabilities

- `creatures-ai`: when an island's creatures run.

## Impact

`scripts/ai/island_rest.gd` (new), `scripts/ai/creature_spawner.gd`; tests in `test_la_isla_descansa.gd`.
