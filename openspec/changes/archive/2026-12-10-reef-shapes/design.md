# Design: reef-shapes

## Decisions

- **D1. A table beside the growth table, applied after it.** `IslandGrowth.at_index` gives the stage's chain (grid, land, zones, walks); `IslandShapes.at_index` copies it with the dealt family and facing. Both are pure lookups over shipped data and the run seed, so every peer paints the same island. Adding a family is a row, not a script.
- **D2. Three turn patterns in the painter.** `ARC` is the painter as it was (turns spread along the spine, one way). `HOOK` runs straight along the long axis and makes every turn in the last 35% of the spine. `ESE` turns one way over the first half and back over the second. A bar is an `ARC` with a small bend. An arc draws from the seed exactly as before.
- **D3. A family's spine comes from the grid and the land, not from a scale of the stage's spine.** The stages' spines run from 80 to 260 tiles; only a coil packs 260 tiles into 128 by 128. So a family with a `span` takes its length from the grid's long side and its half-width from the stage's land over twice that length. One row serves every stage it is dealt at.
- **D4. Families name their stages.** Measured (below): the hook passes the island checks at stages 1 and 2, the S and the bar at stages 1 to 3, and nothing but the coil holds the largest reef's walks. So `herradura` and `anzuelo` are dealt at stages 1 and 2, `ese` and `barra` up to 3 (narrowed to stage 3 alone, see the last section), `caracol` from 4.
- **D5. Unused first, the card with the fewest stages left first.** With the stages above, islands 3 and 4 take the horseshoe and the hook in the deck's order, island 5 the S or the bar, island 6 the coil: four families in every run, and which reef is which changes with the seed. With every held card used (a run past island 6), any card but the one before.
- **D6. Shorter walks for wide shapes.** The island checks ask for a far end and zones a long walk apart; a bar 30 tiles wide cannot give the walk of a strip 15 wide. A family's `walk_scale` (0.7 to 0.8) lowers the least far-end walk, the least zone spread and each zone's least walk. The largest reef keeps its full walks because only the coil is dealt there.
- **D7. Facing is dealt, not drawn from the land's seed.** Four facings shuffled once a run and dealt in turn: two reefs in a row never face the same way. A quarter turn needs a grid whose short side is at least 85% of its long side (stages 3 and 4) and a family that takes it (the bar does not: it is cut short on the 112 side).
- **D8. The lee stays west.** The owner decided "lee rule = west ray only" for the island generator. A mirrored or turned shape puts different coast to the west, so the beach moves round the island without the rule changing.

## Measured

Each family at each stage it is dealt at, seeds 1 to 6, facing 0: attempts until a valid island (6 is the least), no fallback anywhere.

| family | stage 1 | stage 2 | stage 3 | stage 4 |
| --- | --- | --- | --- | --- |
| herradura | 6 | 6 | | |
| anzuelo | 11 | 10 | | |
| ese | 9 | 7 | 11 | |
| barra | 7 | 6 | 13 | |
| caracol | | | | 18 |

Tried and dropped: the hook at stages 3 and 4 and the bar at stage 4 (200 attempts, every seed on the fallback: zones too close and no room for the empty raft); an S of two 90 degree curves (the spine is cut to fit and fails its shortest length); the bar turned a quarter at stage 3.

## Reference games

`reference/` is not cloned in this cloud checkout, so no file is named here. The adversarial review of 2026-12-10 did clone and read them, and two of its findings are the ideas used: Shattered Pixel Dungeon deals its special rooms from a deck shuffled once per run so they do not repeat (`SpecialRoom.initForRun()`), and its regions differ in kind, not only in size. We take the deck and nothing else: no code, tables or text. Don't Starve Together builds its world from different biomes; nothing is taken from it.

## Risks

- A wide reef is quicker to cross, so islands 3 to 5 press a little less than a strip of the same land. The run bot is measured after (tasks).
- Every pinned reef hash moved. The first Windows run is still the cross-platform check.
- A coil is the only family at stage 4 and later, so two coils in a row can only differ by facing.

## After the older tests (2026-12-10)

- **The S and the bar are dealt at stage 3 only.** The deal already gave them to island 5 alone (D5), and the floor below made the S miss the first reef's walks in one facing (50 attempts, fallback). Their rows now say `stages = (3, 3)`.
- **A floor under the scaled walk bands (`NEAR_FLOOR_S`, 12 s).** A family's `walk_scale` brought the lobster traps and the empty raft inside the first ten seconds on two of 80 seeds (run seed 3 island 3, run seed 16 island 4), so a raft's rope lay by the landing. A scaled minimum no longer goes under the lesser of the stage's minimum and 12 s. After it: 0 of 160 islands (seeds 1 to 40, islands 3 to 6) with a raft's rope within 10 s, no fallback, attempts per 40 islands 23-27 (island 3), 21-29 (4), 49-55 (5), 85 (6).
- **Island 5's tour is shorter than before.** An S or a bar fits a shorter spine in 128 by 112 than the curled arc did: collect-everything tour with holds 129-151 s (median 139), where the arc gave 147-179 (median 168). Medians now: island 3 113 s, island 4 143 s, island 5 139 s, island 6 199 s. Longer S shapes (two curves of 110 to 170 degrees, spans 1.4 to 2.0) and a longer hook were tried for stage 3: every seed went to the fallback, the spine is cut at the grid's edge. So the tour grows from the early reefs to the last, not at every step; reef-growth's test is pinned again to say that. Owner call recorded in TASKS.md.
- **Run bot, seeds 1 to 20, after the shapes** (before: #144's table): careful solo 17 (17), careful four 17 (18), lone rusher 2 (3), novice solo 0 (0), four novices 0 (1). The novice solo ends on island 2: 1, 3: 11, 4: 6, 5: 2.
- **Pinned again:** the hash of island 3 and of island 6 for run seed 1; tests that read a reef's walk bands read the shaped chain (`ReefSamples.shaped`); the novice bot's test no longer pins that seed 1 loses.
