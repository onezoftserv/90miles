# rodear-la-balsa: the raid crabs go round the raft

## Why

A hunt through whole runs on main of 2026-12-22 (run seed 232, one player) found a raid that never ended. The crabs called home had a beached raft on the straight way to their nest. A raid crab may not come within 1.25 tiles of a raft, but its way was planned as if it could, so it walked up to the edge, was refused the step, planned the same way again and stood there for the rest of the stay. While one crab is out the raid is not over, so no later night brought another, the nest could not be kicked in, and the crabs stood beside the raft by day.

The same happens with a lit fire or a lamp on the way.

## What Changes

- A raid crab plans its way round beached rafts, lit fires and the lights that hold it.
- When there is no way round (the player it wants is behind the light), it goes up to the edge and holds there, as today.
- A crab going home that has stood still for 8 seconds digs itself in where it is, so a raid always ends.

## Impact

- Spec: `creatures-ai`.
- Code: `game/scripts/ai/night_raid.gd`. No data, art, text or network change; the host runs the crabs as before.
