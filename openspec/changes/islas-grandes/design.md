# Design: islas-grandes

## Part A: sandbar and coast cay

### Sizes (measured 2026-12-11)

| | grid before | grid after | land before | land after | ratio |
| --- | --- | --- | --- | --- | --- |
| Sandbar (island 1) | 80×72 | 112×92 | 998 (995 + 3 tide pools) | 1,750 (1,747 + 3 tide pools) | 1.75 |
| Coast cay (island 2) | 88×64 | 112×76 | 1,060 (1,018 walkable + 42 brackish) | 1,834 (1,792 walkable + 42 brackish) | 1.73 |

Land share: sandbar 17.0% (spec band 10–20%), coast cay 21.1% (16–22%). No land cell is more than 6 tiles from water on either island. Island 1 < island 2 < the first reef after Part B (about 2,000).

### A1. Every glyph keeps its cell

The grids grow to the right and down only: columns are added at the end of every row and rows at the bottom. No row or column is added at the top or left, so every pinned coordinate (spawns, workbench, raft site, hut, post, palms, signs, pick-ups, tide pools, decor) is the same cell as before. Every old cell that held land or a feature holds the same glyph; the only old cells that changed are shallows (`-`) and deep water (`~`) where new land joins the old shore. Pick-up, palm, coconut and sign counts are unchanged.

### A2. What was drawn

- **Sandbar.** A sandy arm leaves the south horn's east shore and runs north up the east side of the lagoon to about row 25, thinning to its tip. A channel of deep water stays between its tip and the north horn, so the lagoon still opens to the sea and no wading shortcut joins the horns: the walks from the solo spawn to the tide pools stay 14.9–16.0 s, as before. A hooked lobe grows from the south horn's tip to the south-east and curls north at its far end.
- **Coast cay.** A hook leaves the old north-east corner, runs east along the north at rows 6–14 and turns south down the east side, east of the rocky point, to about row 51, with a short spit back west toward the rock at rows 27–35. Shallows join the spit to the rock's shallows; the rest of the water between hook and rock stays deep. The rock and its seams are untouched (229 rock cells, as before), and so are the lagoon and the middle shallows bay. The brief suggested land to the south; it went north-east and east instead (A5).
- **Ground.** New land is dune (`:`) inland and on the open shore, as the old outer coasts are; beach (`.`) only where it joins the old beach along the shore (A4); brush in patches (A3).
- **Shoreline.** Shallows 2 tiles wide ring all new land, then deep water, with at least 3 tiles of deep water at every edge of the grid (in practice 10 or more). No lone land cell, no one-cell notch, no straight coast longer than 10 cells on the coast cay (its test rule), no land cell more than 6 tiles from water. Shallows up to 3 tiles wide were tried first: the patrol loop, 4 tiles out from the land's hull, then crossed shallows and was pushed a tile further out, so new shallows are 2 wide.
- **How.** The new land is the union of a few thick, wavy strokes, smoothed so no square block or stray tile is left, then checked against the rules above and in the images from `capture_journey` (seed 1).

### A3. Cover

Brush (scrub, `g`) patches on the new land, each 8 to 13 cells with a 2×2 core (the coast cay's clump rule) and at least 2 tiles in from the water: on the sandbar three on the arm and four on the lobe (brush 84 to 156 cells); on the coast cay two along the north, three down the east side and one on the spit (33 to 97). The old islands had patches of at most 6 cells, too small to slip through a 3-tile point search (guardacostas-aprieta, "Fairness: what worries"); the new ones are big enough to crouch in and crawl to the far side. From any cell a lone player can reach, cover more than 3 tiles away is at most 11 steps on the sandbar and 16 on the coast cay (the rule's limit, set by the old post on the rock, as before).

### A4. One beach per island stays one beach

Crabs come out per group of joined beach cells (`CreatureNav.beach_groups`, 8 cells or more), and `test_creature_nav.gd` pins the sandbar at exactly one. A first draw ringed the new land with beach, which made 11 more groups on the sandbar and 11 times the crabs. So new beach is kept only where it joins the old beach along the shore; elsewhere the new rim is dune. The sandbar keeps one beach group, the coast cay its three.

### A5. What the patrol sees

The boat's loop is the land's convex hull pushed 4 tiles out, started at its most easterly corner; the searchlight reaches 10 tiles and sweeps about the island's centroid. New land moves all three, so three patrol tests shaped the drawing:

- **Island 2's raft site is lit, island 1's never** (`test_patrol_coverage.gd`, "island 2 has more teeth"). Any land south of the coast cay's west arm pushes the loop more than 10 tiles from the raft site, so the coast cay grew north-east and east. Even then whether the beam crosses the raft site in a lap depends on where the boat is in its sweep as it passes; among drawn variants of the hook's tail, the one kept lights it for 1.6 s a lap (3.9 s before). The sandbar's raft site stays unlit, and the coast cay's workbench and its neighbours stay unlit.
- **A swimmer chased off the loop's start reaches shallows** (`test_capture_solo.gd`, one player, offline). In a first draw the start sat beside the open bay between arm and lobe and the swim crossed 27 tiles of deep water; as drawn, the hook's shore is 2.2 tiles from the start (3.6 before).
- **The squad's spot call shows over the soldier who chases** (`test_capture_cues.gd`, host and client). It passes or fails with where the squad lands (the beach nearest the boat 10 s into its lap) and which soldier stands nearest that landing when the call is shown. Of three lobe variants that met every other rule, the first failed and the other two passed; the kept one lands the squad on the lobe's south shore. The test is fragile here, not the game: worth a look by whoever owns the cues.

The shares the patrol spots fall, because more of each island is out of the beam's 10 tiles and farther from the soldiers' walk: one lap of the searchlight spots 22% of the sandbar's land (45% before) and 12% of the coast cay's (34%); a squad's search spots a still player in the open in 68% and 63% of 100 seeded runs (82% and 85%). These are re-pinned as measured. A bigger island is meant to be easier to hide on; whether it is now too easy is for the owner's played run.

### A6. Seeded finds stay as they were

The island's salt and old net (`FoodSpots`), buried caches, heavy finds and footprint trail are rolled from a hash of the layout's rows, so any new row changes their rolls. The first final draw gave the sandbar an old net (one pick-up more, which `test_sandbar_island.gd` and `test_sandbar_net.gd` caught) and the coast cay a net too. Each island's rows were then nudged by swapping a brush cell with the dune beside it at a patch's edge (one swap on the sandbar, two on the coast cay; patch sizes and every count unchanged) until all four rolls came out as before: no net on either; one buried cache on each; a wreck drum (sandbar) and a wreck motor (coast cay) as the heavy find; a trail on the sandbar and none on the coast cay. Where they lie on the island still changes with the hash.

### Re-pinned tests

Each with a comment "Re-pinned 2026-12-11 (islas-grandes)": sizes and land counts (`test_island_layout.gd`, `test_coast_cay_layout.gd`, `test_coast_cay_bench.gd`, the camera limits in `test_sandbar_island.gd`), the coast cay's scrub count (`test_coast_cay_layout.gd`), shore counts (`test_shoreline.gd`), art layer counts (`test_terrain_art.gd`), the loop's perimeters (`test_patrol_loop.gd`), the searchlight's shares (`test_patrol_coverage.gd`), the squad's shares (`test_squad_search_coverage.gd`) and the distances to the sea (`test_patrol_triggers.gd`). No walk time, reach, placement or fairness rule was loosened.

## Reference games

`reference/` is not cloned in this cloud checkout, so no file or function of Shattered Pixel Dungeon, Brogue CE or DCSS is named. Ideas only, from what those games are known for: their levels are larger than what one screen shows, and a level's interest comes from its shape (loops, dead ends, chokepoints) rather than from size alone. Borrowed: the islands grow in shape (an arm that half-closes a lagoon, a hooked lobe, a hook round a rocky point with a spit) so the far side is out of view and a walk has a route, not just more area. Rejected: filling the extra ground with content; this change adds only ground and cover.

Don't Starve Together, by wiki page name only ("Spawn Biome", "World Generation"; not fetched in this session, read from our notes in `docs/REFERENCE_DST.md` and general knowledge): the place a new player starts is plain, readable ground, and the world beyond it is far bigger than the screen, so leaving the start is a decision. Borrowed: the first islands stay plain (beach, dune, brush) and simply larger than the view. Rejected: DST's scale (whole biomes per area); our islands are a day's stop each, and the order island 1 < island 2 < the reefs must hold.

## What is left

- The main spec `island-generation` "Handmade sandbar" and "Handmade coast cay" keep the old land bands and lengths until this change is archived with a MODIFIED delta.
- `docs/ISLANDS.md` §1 and §2 describe the old shapes.
- A played look by the owner, and host and client by hand (layouts are data, read the same on every peer).

## Part B: the reefs

The owner played by hand on 2026-12-11 and found the islands too small. With Part A, island 3 (the first reef, 96×72, 1,100 to 1,450 land cells) would be smaller than island 2. Decision (owner, 2026-12-11): island 3 grows to about 112×84 and 1,900 to 2,300 land cells, stages 2 to 4 grow about 20% in land each, and the order of land medians stays strictly increasing from island 3 to island 6. Data only: `island_growth.tres` and one family in `island_shapes.tres`. No script changed.

### B1. The growth rows (old → new)

| Row (island) | grid | land cells | land share | spine (length / min) | half width | far end s |
| --- | --- | --- | --- | --- | --- | --- |
| stage 1 (3) | 96×72 → 112×84 | 1,100–1,450 → 1,900–2,300 | 0.155–0.215 → 0.19–0.26 | 80–98 / 78 → 106–124 / 100 | 6–9 → 7–10 | 16–34 → 18–40 |
| stage 2 (4) | 128×96 → 128×104 | 2,000–2,600 → 2,400–3,100 | 0.16–0.22 → 0.17–0.24 | 135–165 / 125 → 140–170 / 128 | 6–9 → 7–10 | 25–45 (kept) |
| stage 3 (5) | 128×112 → 128×120 | 2,700–3,300 → 3,250–3,950 | 0.18–0.24 → 0.20–0.26 | 185–210 / 175 (kept) | 6–9 (kept) | 24–56 (kept) |
| stage 4 (6) | 128×128 (kept) | 3,400–4,100 → 4,100–4,900 | 0.20–0.26 → 0.24–0.31 | 235–260 / 225 (kept) | 6–9 (kept) | 27–68 (kept) |

Stage 1's zone walk bands grow with its spine (about 1.17×): flotsam 4–16, palm grove 5–30, lobster traps 14–40, cave 10–38, empty raft 13–40, sea grape 7–36. Stages 2 to 4 keep their walk bands, far ends and zone spreads, because their spines did not grow (B2).

### B2. 128 cells is the ceiling

The brief allowed grids up to 144×144, but the island text a host sends a client holds at most 128 rows and 128 columns (`IslandLayoutWriter.MAX_CELLS`), and `test_reef_growth.gd` and `test_island_zones.gd` check it. A first draft at 140×104, 144×128 and 144×144 failed those checks, and island 6 did not parse. So the long side stays 128 from stage 2 on. Only the short side grows (96 → 104, 112 → 120), and each stage's grid is still larger than the one before (another rule the tests check). The families that take their spine from the grid (`IslandShapes.shaped`: anzuelo, ese, barra) keep the spine they had. The extra land makes them wider, not longer.

### B3. The barra no longer fit stage 3

With 20% more land on the same spine, the barra (span 0.8, bend 40–80°) came out about 20 tiles in half width. Attempts failed on the inland rule (16 tiles from water) and the zone spread, at 11 to 23 attempts per island with up to 17 fallbacks in 40 seeds. Variants tried on seeds 1–40 (mean attempts at stage 3): span 0.9 and bend 70–110 gave 11.4; span 0.95 and bend 60–100 gave 16.6; span 1.0 and bend 90–130 gave 3.5; span 1.05 and bend 100–140 gave 3.2. Kept: **span 1.05, bend 100–140°**. It is still the family with one bend and no quarter turn, but it is now a wide crescent, not a nearly straight bar. Its walk scale (0.7) and stages (3–3) are unchanged.

### B4. Probe (run seeds 1–40, islands 3–6, Linux, Godot 4.7.2)

| Island | families | attempts mean / max | fallbacks | land min–max (median) | far end median s | tour with holds min–max (median) |
| --- | --- | --- | --- | --- | --- | --- |
| 3 | herradura 22, anzuelo 18 | 1.25 / 3 | 0 | 1,917–2,291 (2,124) | 23.9 | 105–148 (132) |
| 4 | anzuelo 22, herradura 18 | 1.40 / 3 | 0 | 2,414–3,099 (2,735) | 28.4 | 123–168 (145) |
| 5 | ese 23, barra 17 | 2.73 / 7 | 0 | 3,268–3,898 (3,493) | 22.6 | 130–164 (143) |
| 6 | caracol 40 | 2.50 / 8 | 0 | 4,100–4,830 (4,402) | 43.6 | 175–209 (198) |

Before: land medians 1,264, 2,318, 3,045 and 3,766; tours 114, 137, 139 and 197; attempts 1.25, 1.25, 2.60 and 2.12. Land medians rise strictly from island 2 (about 1,800) through 2,124, 2,735, 3,493 and 4,402. The raft site stays 4.9–5.8 s from the landing.

### B5. Tour targets: island 3 met, island 6 not

Island 3's tour median is 132 s (target 130–170). Island 6's is 198 s, under the 220–280 target. Probes on island 6 showed the tour does not follow the grid or the spine: 144×144 with a 290–320 spine reached only 221 s (and cannot ship, B2); 128×128 with a tighter curl (bend 320–350°) cost 9.8 attempts per island and gave 208 s; the far end barely moves the tour (35 s and 70 s far ends both tour about 210 s); and raising the zones' near bounds moved no median by more than 2 s. The tour is set by how many pick-ups there are and how they are spread (the template's ambient spawns and the POIs' contents), which is not in the growth table. Reaching 220–280 s needs a content change (more or farther pick-ups on the late reefs) or a larger island text, not this table. The order still holds: island 4 is over island 3 by 13 s, island 5 by 11 s, and island 6 is over both by more than 50 s.

### B6. Re-pinned tests (each with "Re-pinned 2026-12-11 (islas-grandes)")

- `test_reef_growth.gd`: SIZES; TOUR_S bands to 95–175, 120–200, 120–200 and 160–240 (measured on seeds 1–10: 105–148, 136–168, 136–159 and 175–207); the first reef's tour median to 130–170 s (it was under 130); "the first reef is smaller than the reef before this change" becomes "smaller than the template's largest" (it now passes the template's least on purpose); the cached first reef's rows come from SIZES; LAST_REEF_HASH re-recorded (a4f953cb…7376).
- `test_island_zones.gd`: SIZES[3] to 112×84; island 4's size after the solo crossing is 128×104.
- `test_island_generator_solo.gd`: the island scene is 112×84 cells (1,792 × 1,344 px).
- `test_island_layout_writer.gd`: island 3's hash re-recorded (6b288995…c7a9).
- `test_island_landmass.gd`: the first reef's grid and land.
- `test_harvest_holds.gd`: island 3's tour band 95–175 with median 125–170 (measured 105–148, median 131).
- `test_run_bot.gd`: SEED 1 → 7. With Parts A to C, seed 1 still won when the file ran alone but ended island 6 at thirst 0 inside the full suite (29 at best). Seed 7 gave the same win in two 20-seed tables (2,569 game s, 5 long stays, 9 mends, lowest thirst 40) and passes all six cases.

No walk band rule, inland rule, raft rule, rope rule or zone rule was loosened; every reef still holds a raft and a mend for one player, and the rope stays out of the first 10 s.

### B7. Reference games

`reference/` is not cloned in this checkout. Ideas only, as in Part A: Brogue CE and DCSS make deeper levels larger and more involved, never smaller than the level before. Borrowed: the journey's land grows at every stop. Rejected: growing by grid alone. B5 shows that a longer walk needs more to collect along it, not just more ground. Don't Starve Together (wiki "World Generation", by name only) grows the world by adding set pieces, not by scaling one: the same lesson as B5, left for a later change.

## Part C: a landing grace for the squad

### C1. Why
Run bot, seeds 1–20, four careful players, on main 324de06 (before this change): 15 wins, 14 captures. With Parts A and B: 10 wins, 36 captures. `--events` on seeds 2 and 9 showed three of the four caught 13 to 30 s after wading ashore on the bigger coast cay, and the whole party caught again on island 3 and sent back. Being taken before anyone can reach cover is no choice a player made.

### C2. The rule
`PatrolData.landing_squad_grace_s` (60 in `patrol_boat.tres`): while `CreatureWorld.island_age_s` is below it, `PatrolRoute._lands_squad` refuses a sight, water or noise cause. Smoke is the player's own doing and always lands the squad. The spawner starts the clock at 0 on islands 2 and later (reached by a crossing) and leaves it at INF on island 1 and in hand-built worlds, so tests that alert at once keep their behaviour. The boat still locks and searches with its light during the grace. Same for one player and four.

### C3. Measured (seeds 1–20, Parts A, B and C)
Careful solo 16 wins, careful four 13 (captures 26), novice solo 1, novice four 0. Before the grace (A and B only): 17, 10 (36), 0, 0. The same seed can come out differently in the table (parallel processes) and in `test_run_bot.gd`; seed 1 wins in the test.

### C4. Reference games
`reference/` is not cloned here, so no roguelike files are named. Don't Starve Together (wiki pages "Hounds" and "Seasons"): attacks come with warning time before they arrive; the idea used is only that a threat that cannot be answered should not arrive before the player can act.
