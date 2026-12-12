# Proposal: islas-grandes

## Why

The owner played the first islands by hand on 2026-12-11 and said "the island is too small". Measured before this change: the sandbar (island 1) was 80×72 with 998 land cells, the coast cay (island 2) 88×64 with 1,060; the reefs that follow grow from about 1,300 (island 3) to about 3,700 (island 6). A lone player crossed the sandbar in seconds and saw most of it from one screen (the 640×360 view is 40×22 tiles). The coast guard was also just made faster than a running player (guardacostas-aprieta), so a lone player needs more ground and more cover to break its sight.

## What Changes

### Part A: sandbar and coast cay

- **The sandbar grows to 112×92 and 1,750 land cells** (1,747 plus its 3 tide pools; 1.75 times). A long sandy arm runs north up the east side of the lagoon from the south horn, leaving a deep channel to the north horn, and a hooked lobe grows from the south horn to the south-east.
- **The coast cay grows to 112×76 and 1,834 land cells** (1,792 walkable plus its 42 brackish lagoon cells; 1.73 times). A hook leaves the north-east corner, runs east along the north and turns south on the east side of the rocky point, with a short spit back toward the rock. The big shallows bay in the middle is left as it was. Land went north-east and east rather than south: land south of the west arm would push the patrol's loop away from the raft site, and island 2's raft site must stay inside the searchlight's sweep (design.md A5).
- **Every existing glyph keeps its cell.** The grids grow to the right and down only; new land is ground and cover (beach, dune, brush) joined to the old land. No pick-up, palm, sign, workbench, raft site, spawn, decor or POI moves or is added; item counts are unchanged.
- **More cover.** Seven brush patches of 8 to 13 cells on the sandbar's new land (brush 84 to 156 cells) and six of 9 to 13 on the coast cay's (33 to 97).
- Island 1 (1,750) is smaller than island 2 (1,834), and both are smaller than the first reef after Part B (about 2,000).

Only data: `game/resources/islands/sandbar.tres` and `coast_cay.tres`. No script, autoload or signal changes.

### Part B: the reefs

- `island_growth.tres`: stage 1 (island 3) grows from 96×72 and 1,100–1,450 land to 112×84 and 1,900–2,300; stages 2–4 gain about 15–20% land (grids 128×104, 128×120, 128×128: the island text a host sends is capped at 128 cells a side). Land medians over seeds 1–40: 2,124, 2,735, 3,493, 4,402.
- `island_shapes.tres`: the barra family becomes a wide crescent so it still fits stage 3.

### Part C: a landing grace for the squad

- With the bigger islands, the run bot's four careful players were caught within 30 s of wading ashore far more often (captures 14 → 36 over seeds 1–20). For 60 s after the creatures of an island reached by a crossing start, a sight, water or noise alert lands no squad (smoke still does): `PatrolData.landing_squad_grace_s`, `CreatureWorld.island_age_s`, checked in `PatrolRoute._lands_squad`.

## Solo

Every rule here works with exactly 1 player, offline: the islands are data and read no party size. A lone player on the sandbar has more land than before and reaches every new cell on foot or wading from the solo spawn, and the walks from the solo spawn to every palm, tide pool, pick-up, the workbench and the raft site are the same length as before (checked cell by cell). The existing 1-player tests on both islands (`test_island_layout.gd` "a solo player walks the crescent", `test_coast_cay_layout.gd` "a lone arrival's walks", `test_capture_solo.gd`, `test_coast_cay_solo.gd`) pass unchanged.

## Capabilities

- Modified: `island-generation` (ADDED "Bigger handmade first islands", "Handmade islands grow without moving a feature"); `creatures-ai` (ADDED "Landing grace before a squad").

## Impact

- Changed: `sandbar.tres`, `coast_cay.tres`; test files re-pinned (sizes, land counts, shore and art layer counts, the coast cay's scrub count, the patrol loop's perimeters, the searchlight's and the squad's measured shares, the distances to the sea, the camera limits).
- The main spec `island-generation` ("Handmade sandbar": 940–1,100 land cells and an arc of about 90 tiles; "Handmade coast cay": 1,000–1,150 land cells and a long axis of about 60 tiles) carries the old numbers. This change adds requirements only; those texts must be brought in line when the change is archived. The searchlight shares (45% and 34%) and the squad's (82% and 85%) are pinned in tests and in guardacostas design notes, not in a main spec.
- `docs/ISLANDS.md` §1 and §2 describe the old shapes.
