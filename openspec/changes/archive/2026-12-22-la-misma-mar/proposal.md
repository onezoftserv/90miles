# la-misma-mar: the run's seed deals its seas too

## Why

A run's seed fixes its islands, people, loot, forks and weather. It does not fix what lies between them: the shell rolls every crossing with dice nobody seeds, so the length, the squall, the sharks, the rocks and what floats by are different each time the same run is played. Two results, both measured on 2026-12-22 by the thread that planned the daily run:

- on the same eight seeds with four seas each, the careful bot both landed and lost on seven, so the seed in a bug report cannot bring the run back;
- a daily run or a shared seed would be a raffle.

The run bot never showed it, because it put seeded dice of its own in the shell.

A second leak was read in the code and is confirmed here by playing twelve seeds three ways. An island's unknown plants keep off whatever lies on the ground, and what the party left on the island before is still counted while it is being freed. So the plants moved on every island after the first when the last one was left tidy or littered. Nothing else moved: people, creatures, loot, heavy finds, caches and routes stood in the same cells.

## What Changes

- Each crossing has dice of its own, from the run's seed, the island it leaves, its route and how many times the run launched that route from there. The same run meets the same seas. A party sent back to try again meets another sea, the same one for everybody who is sent back.
- Its length, squall, sharks, beats and extras are dealt apart, so a squall already in the sky or a bigger party changes that part and not the whole sea. The creatures that ride along are dealt from the same place.
- A run put down and gone on with meets the sea it would have met.
- The unknown plants no longer see what lay on the last island.
- The run bot plays the game's own seas, and its table can ask for others (`--sea=<n>`).

No chance, length, weight or damage changes.

## Capabilities

### New Requirements

- `crossing`: "The run's seed deals its seas".

### Modified Requirements

- `crossing`: "Threat plan".
- `island-generation`: "Unknown plants on the islands".

## Impact

- `scripts/crossing/sea_dice.gd` (new), `crossing_plan.gd`, `crossing_creatures.gd`, `scenes/crossing/crossing.gd`, `scenes/shell/game_shell.gd`, `scripts/run/run_record.gd`, `run_snapshot.gd`, `scripts/ai/creature_world.gd`, `perch_ride.gd`, `scripts/identify/matas.gd`.
- Every bot number measured per seed before this change was measured on other seas and other plants: compare rows, not runs ("What shifts" in design.md).
- A run kept from an earlier version goes on; its count of launches starts at none.
