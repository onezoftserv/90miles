# Proposal: reef-growth

## Why

The design review of 2026-12-10 found that every reef of the journey is the same island: 128×96 tiles, 2,000–2,600 land cells, five zones (six on half of them). Islands 3 to 6 differ only by `la-travesia`'s ramp, so the game does not grow from island to island, and the collect-everything tour (131–164 s with the harvest holds) sits under the 3-minute target on the late islands. `island-zones` named this as its follow-up ("a per-stage template is a data change once the owner wants it").

## What Changes

A reef's size, land, zone count and walk bands now come from a growth table keyed by the journey's ramp stage. All numbers are data in `game/resources/island_growth.tres`; the template `reef_traps.tres` is untouched.

**The table** (island-generation "Growth table")
- `island_growth.tres` holds one row per (chain, first stage). `IslandGenerator.generate` reads the row for `Journey.stage(index)` and generates from the template with the row's fields in place of the template's. A chain with no row, or an index before the ramp, is generated from the template alone.

**Four reefs, each bigger** (island-generation "A reef grows along the journey")

| Island (stage) | Grid | Land cells | Spine (tiles) | Zones | Far end (s) |
| --- | --- | --- | --- | --- | --- |
| 3 (1) | 96×72 | 1,100–1,450 | 80–98 | 4–5 | 16–34 |
| 4 (2) | 128×96 | 2,000–2,600 | 135–165 | 4–5 | 25–45 |
| 5 (3) | 128×112 | 2,700–3,300 | 185–210 | 5–6 | 24–56 |
| 6 (4) | 128×128 | 3,400–4,100 | 235–260 | 5–6 | 27–68 |

**Zones by stage** (island-generation "Zones by stage")
- Every reef has the lobster traps, the flotsam line, the palm grove and the empty raft: the raft's materials (8 driftwood, 9 rope, 2 inner tubes) and the coconuts never depend on the stage.
- Island 3 draws none or one of the cave and the sea grape thicket; island 4 draws exactly one of them; islands 5 and 6 always have the cave and roll the thicket (0.5 and 0.75).
- A drawn count is a new template rule (`ChainData.rolled_poi_count`): draw a number, then pick that many rolled zones by weight.

**Long reefs stay long** (island-generation "One arc and a shortest spine", "Zones spread")
- A grown reef's spine bends as one arc (`shape_even_turns`), and a spine the grid cut under the row's shortest (`shape_min_spine_tiles`) is rerolled before anything is painted.
- Islands 5 and 6 ask their two farthest zones to lie 32 s and 44 s apart on foot (`poi_spread_walk_s`): a long island whose zones bunch on one arm is rerolled.

**The tour grows** (island-generation "Reef cay tour")
- Measured on run seeds 1–10 (walking plus harvest holds): island 3 112–127 s (median 120), island 4 132–166 s (150), island 5 160–182 s (173), island 6 177–206 s (196). Before: 131–164 s on every island.

## Solo

Nothing in generation reads the party. Every band is a lone arrival's walk from the first landing cell. Each row keeps a raft's and a mend's materials and the grove on the island, so exactly 1 player, offline, can mend, rebuild and drink on every reef. `test_reef_growth.gd` lands one offline player (no hosting, no port, no second peer) on islands 3 to 6 in turn and checks size, landing, raft, reach and materials; `test_island_zones.gd` still walks and mends alone on the first and last reef.

## Capabilities

- Modified: `island-generation` (reef contents, reef walks, the tour, the island text, generation cost; new: the growth table, growth along the journey, zones by stage, the arc and shortest spine, zone spread, a fallback per stage).

## Impact

- Built on `island-zones` (not yet archived): its "Reef cay contents", "Reef cay walks", "Reef cay tour", "The bigger reef travels" and "Generation cost" are restated per stage here, so `island-zones` archives first.
- The hash of every generated reef of a run changes. Re-recorded on Linux: island 3, run seed 1 (`test_island_layout_writer.gd`); new: island 6, run seed 1 (`test_reef_growth.gd`). The template's fallback island (run seed 9090, index 0) does not move.
- A client with another growth table builds another island; the hash check already sends it the host's text (island-generator "Generated islands between peers"). The largest text measured is 17.4 KB of 64 KiB; grids stay inside the parser's 128×128.
- `la-travesia`'s seep counts (2, 3, 4, 5 cups per head; thinning by stage) now hold on a reef that has a cave: every late reef, and the early reefs that draw one.
- Tests re-pinned with a dated reason: `test_island_landmass.gd`, `test_island_validation.gd`, `test_island_pois.gd`, `test_generated_pickups.gd`, `test_island_generator_solo.gd`, `test_island_zones.gd`, `test_island_layout_writer.gd`. New: `test_reef_growth.gd`.
- Not here: other chains, growth of the ambient pick-ups or creatures with island size, new zone kinds, art.

## Calls made without the owner (for review)

1. **The first reefs hold 4–5 zones, not the 3–5 asked.** `la-travesia` "The ramp" keeps a raft's materials on every reef, which takes the traps (rope), the flotsam line (inner tubes) and the empty raft (wood); the grove is the only water a reef without a cave has. A 3-zone first reef would drop one of the four. Each is a row edit away (`guaranteed_poi_ids`, `rolled_poi_count`).
2. **On island 3 the fifth zone rarely fits**: about a quarter of 200 first reefs have one (31 a thicket, 18 a cave). Four zones 16 tiles apart nearly fill a 90-tile island.
3. **The first reef's tour is about 120 s, not 110 s.** The grove's climbs are 10 s of it. A shorter island leaves too little lee beach for the flotsam line and the grove.
4. **The last reef is a 128×128 arc of 285–320°**, not a wider grid: the island text's limit stays 128×128.
