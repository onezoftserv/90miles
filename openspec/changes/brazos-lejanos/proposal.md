# Proposal: brazos-lejanos

## Why

After islas-grandes, collecting everything on the last reef took about 198 s, short of the 4 to 5 minutes asked for, and island 5 (143 s) was barely longer than island 4. The far arms of the long late reefs held little: a lone player who walked out there found nothing.

## What Changes

- A growth row can name `extra_ambient_resources`: pick-ups its stage lays after the chain's own (never instead of them).
- A spawn entry can name `far_share`: on a generated island, its cells must be at least that share of the walk to the farthest land from the first landing cell. Such an entry lays what fits (at least one) instead of failing the island.
- Stage 3 (island 5) lays 3 hicaco and 3 dry grass on its far half; stage 4 (island 6) 4 hicaco and 7 dry grass. No driftwood: a reef's 8 driftwood are its raft and mends, and stay exact.

## Solo

Generation only, the same for one player and four (the party's per-head scaling applies to the counts as to every ambient pick-up). A lone player walking to the far arms finds fruit and fuel there; `test_far_arms.gd` checks the cells.

## Capabilities

- Modified: `island-generation` (ADDED "Far arms of the late reefs").

## Impact

`island_growth_row.gd`, `island_growth.gd`, `spawn_entry_data.gd`, `poi_placer.gd`, `island_growth.tres`; `test_reef_growth.gd` (hash and template check re-pinned), new `test_far_arms.gd`.
