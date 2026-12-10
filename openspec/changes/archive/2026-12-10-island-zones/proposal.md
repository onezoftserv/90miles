# Proposal: island-zones

## Why

The design review measured the generated reef on 2026-12-07: about 1,125 land cells on a 72×26 tile island. One player walks its length in 16 s and collects everything in 46 s of walking; the raft site is 1.7 s from the landing; half the land is empty rock and scrub; every reef index measures the same. `la-travesia` made a run four reefs long, and its design wants 7–9 minutes ashore per island. `la-travesia`'s proposal names this change as the next one ("bigger reefs, review rows 4 and 5"). The owner asked on 2026-12-08 for the redesign to keep being built without waiting for answers, so the calls below were made by the builder and are listed for review.

## What Changes

All numbers are data in `game/resources/chains/reef_traps.tres` and `game/resources/pois/`, provisional until the owner has walked a reef.

**A bigger, deeper reef** (island-generation "Landmass", "Reef cay walks")
- The grid is 128×96 (it was 96×64); land is 2,000–2,600 cells (1,000–1,300); every land cell is within 16 tiles of water (10).
- The spine is 130–170 tiles long and bends 150–210°, so the island is a horseshoe round a bay and the far end is 25–45 s from the landing (9–22 s).
- The raft site is 3–8 s from the landing (0.5–3 s).

**Zones** (island-generation "POI placement", "Reef cay contents")
- Every reef has five zones, each with one job, their anchors at least 16 tiles apart (12): the flotsam line (floats and jugs, 4–15 s), the palm grove (coconuts, 8–30 s, now on every reef), the lobster traps (rope and food, 12–45 s), the limestone cave (water and shade, 15–40 s) and a new one, the empty raft (*la balsa vacía*: planks and rope, 20–45 s, on the far rock shore).
- About half the reefs have a sixth: the sea grape thicket (*el uvero*: 4 sea grapes in the scrub, 10–40 s).
- Two of the six traps hold a lobster.
- Both new POIs are data only: `balsa_vacia.tres` and `uvero.tres`, with items that already exist.

**The raft's materials are spread** (island-generation "Reef cay contents")
- The 8 driftwood lie in three places: 3 on the beach, 2 on the rock shore at least 30 tiles apart, 3 at the empty raft. Rope is 6 at the traps, 2 on the flotsam line and 1 at the empty raft (9, it was 8).
- Under a raft's driftwood and rope lie within 10 s of the landing; a mend's (1 driftwood, 1 rope) does.

**Speed** (island-generation "Validation")
- The integer grid searches and the height passes no longer allocate a vector per step; an attempt whose far end is outside its band is rejected before its POIs are tried, and a failed placement is not written and checked again. An island on the doubled grid costs about 0.3 s (0.25 s on the old grid).

## Solo

Nothing in generation reads the party. Every walk band is a lone arrival's, measured from the first landing cell. One offline player reaches every pick-up, palm, the cave and the raft site over land and shallows, finds a raft's and a mend's materials on the island, mends alone and travels alone; `test_island_zones.gd` proves each with exactly 1 player, with no hosting, no port and no second peer, on 20 run seeds at islands 3 and 6.

## Capabilities

- Modified: `island-generation` (landmass size, POI spacing and count, reef contents, reef walks, validation order).

## Impact

- Built on `la-travesia` (per-head scaling, the ramp and the journey are untouched; its rope counts move from 8 to 9 on a solo reef).
- The island hash of every generated reef changes. The recorded hash (island 3, run seed 1) is re-recorded, and the fallback island's hash is recorded for the first time, both on Linux.
- A mismatched client's island text is 13.2 KB of the 64 KiB `receive_island` accepts; rows are 128 columns, the parser's limit.
- Tests re-pinned with reasons: `test_reef_traps_data.gd`, `test_island_landmass.gd`, `test_island_validation.gd`, `test_island_pois.gd`, `test_generated_pickups.gd`, `test_island_generator_solo.gd`, `test_island_layout_writer.gd`. New: `test_island_zones.gd`.
- Not here: other chains, tides and the reef flats, the empty raft's morale change and its marked variant, a moray in the traps, a difference between reef indexes beyond `la-travesia`'s ramp, art for the two new POIs.

## Calls made without the owner (for review)

1. **The spine is 130–170 tiles and bent into a horseshoe, not 80–110 and nearly straight.** A straight island of 2,000–2,600 cells with a half-width of 10–16 is at most 112 tiles long on a 128-wide grid: its far end measured 21–28 s, under the 25–45 s asked. The horseshoe gives 25.5–35 s. The land is about 14–18 tiles wide (read off printed maps) instead of 20–32, so less of it is empty interior.
2. **The collect-everything tour is 64–104 s (median 86), not the 150 s asked.** See design.md "The tour": with this much land the tour is about twice the island's length. The test pins 60 s.
3. **The empty raft is on every reef**, with planks and rope only. `docs/ISLANDS.md` has it at 20% with a tube, a jug and a morale change; those wait for their own change.
4. **The grove is on every reef** (it was on half), and the sea grape thicket takes its place as the rolled zone.
5. **The trap lobsters do not come back** (respawn never), like the trap rope.
