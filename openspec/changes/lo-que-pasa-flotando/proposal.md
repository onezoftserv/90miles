# lo-que-pasa-flotando: things that float by

## Why
The crossing review (docs/reviews/2026-12-22-crossing-review.md, finding 7) found that a third of the middle crossings run through eight or more rocks, debris and flotsam in a row with nothing else between, and that all the waters look the same. Rolling more hazards would change the difficulty, which is not this change's to do. The strait is also where the game's subject is, and the sea shows none of it.

## What Changes
- One thing floats by on a short crossing and two on a longer one, in the quiet stretches: an empty raft, one the coast guard marked, a '50s taxi with nobody in it, the list for a line, a cake with its table, a made bed, a holed boat, flowers, dominoes, a board, an open cooler. Eleven in all, in one data file.
- Somebody aboard says a line about it.
- None comes twice in a run's first five crossings.

## Impact
- `crossing_sights.gd`, `sea_sight_data.gd`, `sea_sight_table.gd`, `sea_sights.tres`, one node in `crossing.tscn`. The pictures are ones the islands already have.
- Spec: crossing.
- Drawing only. It passes far to one side, cannot be grabbed and hits nothing. Every peer works out the same ones; nothing is sent.
- With exactly 1 player, offline, the same, and the lone rider says the lines.
