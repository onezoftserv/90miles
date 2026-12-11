# Design: brazos-lejanos

## Measured (run seeds 1–20, collect-everything tour with holds, medians)

| Island | Before | After |
|---|---|---|
| 3 | 131 s | 131 s (no extras) |
| 4 | 145 s | 145 s (no extras) |
| 5 | 143 s | 155–162 s |
| 6 | 198 s | 210–222 s (longest seeds about 235 s) |

## Decisions (made by the lead, 2026-12-11)

- **No driftwood in the extras.** A first try with driftwood broke the pinned reef economy (8 driftwood: a raft and a mend) and made late reefs easier. Hicaco (cocoplum, which no island laid yet) and dry grass reward the walk with food and fuel instead.
- **The 4–5 minute target is not met, and that is kept.** Laying more far-arm pick-ups gave less and less (a far half only holds so many cells 20–24 tiles apart, and the greedy tour already walks to the ends for the zones), and more stuff makes the last reef easier, against the review's "harder for a careful player". Longer tours need longer spines, and the long side is capped at 128 cells by the island text a host sends (`IslandLayoutWriter.MAX_CELLS`). The time a person spends on a late reef is also set by the night wait and the raft work, not only by this walk.
- **A far entry never fails an island.** With a strict share (0.8) or a large spacing the fallback island could not lay them and generation failed; such an entry now lays what fits, at least one.
- `far_share` is a share of the island's own farthest walk, not seconds, so it fits every family and facing.

## Reference games

`reference/` is not cloned in this environment, so no roguelike files are named. Don't Starve Together (wiki page "World Generation"): far parts of a map hold their own resources, which gives a reason to walk out; the idea is used in our own form only.
