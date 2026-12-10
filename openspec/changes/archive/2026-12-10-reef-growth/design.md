# Design: reef-growth

## Context

- `island-generator` builds a chain's island from `ChainData` (the template), the run seed and the island index; `island-zones` made the reef 128×96 with five or six zones and timed walk bands.
- `la-travesia` made the journey six islands, the last four reefs, and gave each index a ramp stage (`Journey.stage`: 0 on islands 1–2, then 1 to 4).
- Measured before this change (Linux, Godot 4.7.2, run seeds 1–10): the tour is 131–164 s with harvest holds at every index.

## Decisions

### 1. A growth table beside the template, read by ramp stage

`game/resources/island_growth.tres` is an `IslandGrowthData` holding `IslandGrowthRow`s. A row names a chain, the first stage it holds for, and the fields it replaces: `grid_size`, `land_cells`, `land_fraction`, `max_inland_distance_tiles`, the four `shape_*` fields, `raft_site_walk_s`, `far_end_walk_s`, `poi_walk_s`, `poi_spread_walk_s`, `poi_count`, `guaranteed_poi_ids`, `poi_chances`, `rolled_poi_count`.

`IslandGrowth.at_index(chain, index)` returns a copy of the template with the row's fields, or the template itself when no row holds. `IslandGenerator.generate` calls it once and uses the result for every attempt, every check and the fallback. The copy keeps the chain's id, so `IslandSeeds` and the layout's names do not move. `IslandSource`'s cache key gains the stage.

*Rejected:* four chain files (`reef_traps_1` to `_4`): the journey, the NPC rules, the creature rules and the texts all name `reef_traps`, and a chain file repeats 60 fields to change 15. *Rejected:* a `stages` array inside `ChainData`: the rows are generator tuning, not content, and `scripts/data/` holds content-model classes only; the three new classes live in `scripts/levels/generation/`. *Rejected:* scaling by a formula (grid × factor per stage): bands and zone lists do not scale by one number, and a table is what the owner edits.

### 2. Index before the ramp means the template

Stage 0 (an index of 1 or 2, the dev playground's default, the template's own fallback at index 0) reads no row. The template stays a valid island on its own, and its recorded fallback hash does not move.

### 3. The rows

| Field | Island 3 | Island 4 | Island 5 | Island 6 |
| --- | --- | --- | --- | --- |
| `grid_size` | 96×72 | 128×96 | 128×112 | 128×128 |
| `land_cells` | 1,100–1,450 | 2,000–2,600 | 2,700–3,300 | 3,400–4,100 |
| `shape_length_tiles` | 80–98 | 135–165 | 185–210 | 235–260 |
| `shape_bend_degrees` | 170–215 | 170–215 | 235–270 | 285–320 |
| `shape_min_spine_tiles` | 78 | 125 | 175 | 228 |
| `far_end_walk_s` | 16–34 | 25–45 | 24–56 | 27–68 |
| `poi_spread_walk_s` | none | none | 32 | 44 |
| `poi_count` | 4–5 | 4–5 | 5–6 | 5–6 |

The grid cannot pass 128×128 (the island text's parser), so the later reefs grow by bending further: a spine of length L bent θ as one arc has radius L/θ and must fit 2·radius plus the half-widths inside the grid less its margins. 245 tiles at 300° has a radius of 47.

### 4. One arc, and a shortest spine

The template draws each turn anywhere along the spine. A long spine drawn that way is often a hook that leaves the grid and is cut from its end: measured on the 128×128 row, about 13 of 16.6 attempts per island were cut to 100–220 tiles. `shape_even_turns` puts one turn in each equal stretch of the spine, moved up to a quarter stretch by the seed, so the spine is one arc. `shape_min_spine_tiles` rerolls what is still cut short, before heights are made. With both, island 6 takes 2.7 attempts instead of 16.6. Both default to off, so the template's draws and hash are unchanged.

### 5. Zones spread

A long island is a long tour only when its zones lie on both arms. On the 128×128 row without a rule, tours of 84–136 s of walking came from islands of the same length; the walk between the two farthest zone centres told them apart (22–29 s against 47–56 s). `poi_spread_walk_s` asks for that walk: the placer measures it with one extra walk map after the zones are placed and stops the attempt there; the validator repeats it. Islands 3 and 4 ask nothing (their tours are already tight).

*Rejected:* a tour floor in the validator: the tour is one walk map per stop, about thirty per island.

### 6. A drawn number of zones

`ChainData.rolled_poi_count` (unset by default) draws how many rolled zones an island gets, then picks them one at a time by weight (`poi_chances`), like the route roll. Island 3: 0–1 of the cave and the thicket; island 4: exactly 1, the cave twice as likely. Islands 5 and 6 keep the template's rule (each rolled zone on its own chance). The draws are made on relaxed attempts too, so the stream does not move; relaxed attempts place none of them.

Every row guarantees the flotsam line, the palm grove and the empty raft beside the signature traps. See proposal.md "Calls made without the owner" 1 for why the least is four.

### 7. A fallback per stage

The fallback is the first valid attempt for the chain's fallback seed and index 0 of the chain as it is generated, so a capped island 6 falls back to a 128×128 island, not the template's. `IslandGenerator.spare_island` is that search. All four are found within the cap and pass their stage's checks (`test_reef_growth.gd`).

### 8. Measured (Linux, Godot 4.7.2, run seeds 1–10, a shared and busy machine)

| Island | Land (median) | Zones | Attempts | ms per island | Tour with holds (median) | Walking only |
| --- | --- | --- | --- | --- | --- | --- |
| 3 | 1,111–1,450 (1,252) | 4–5 | 1.0 | 245 | 112–127 s (120) | 55–70 s |
| 4 | 2,001–2,559 (2,357) | 5 | 1.0 | 325 | 132–166 s (150) | 74–103 s |
| 5 | 2,872–3,238 (3,067) | 5–6 | 1.4 | 538 | 160–182 s (173) | 101–119 s |
| 6 | 3,405–4,036 (3,801) | 5–6 | 2.7 | 807 | 177–206 s (196) | 114–143 s |

The largest island text is 17,390 bytes of 65,536.

### 9. Recorded constants (Linux)

- Island 3, run seed 1: `58d9ca0f…69f3` (was `68121d3d…04be`), `test_island_layout_writer.gd`.
- Island 6, run seed 1: `fd59c7f6…18f4`, new, `test_reef_growth.gd`.
- The template's fallback (run seed 9090, index 0): unchanged, `test_island_zones.gd`.

## Solo

Generation never reads the party. Each row keeps one player's raft and a mend on the island and the grove's coconuts. `test_reef_growth.gd` "one player lands on four growing reefs" runs a real offline session with exactly 1 player.

## Reference games (ideas and structure only; nothing copied)

`reference/` is not cloned in this build, so nothing below was read from source here; each line cites what `openspec/changes/archive/2026-12-10-island-generator/design.md` ("Reference games") and `docs/REFERENCE_DST.md` already record.

- **Shattered Pixel Dungeon**, borrowed (island-generator: `Dungeon.seedForDepth`; and, from memory and not re-read here, `levels/RegularLevel.java` with the per-region level classes giving more rooms to deeper regions): a level's size is a function of how deep it is, read from a few numbers, not a separate level type. Our depth is the ramp stage and the table is `island_growth.tres`. *Rejected:* growing by adding rooms; our island is one landmass, so it grows by spine length and bend.
- **Shattered Pixel Dungeon**, borrowed (island-generator: `builders/LoopBuilder.java` `curveEquation`): a level outline that follows one smooth curve. `shape_even_turns` makes the spine that curve instead of a random walk of turns.
- **Brogue CE**, borrowed (island-generator: `Architect.c` `buildAMachine`, distance bounds): placement bounds relative to an origin, kept in data. The zone bands per stage and the spread between the two farthest zones are more of the same. *Rejected:* one level size at every depth (Brogue's, from memory), the thing this change removes.
- **Brogue CE**, borrowed (island-generator: `RogueMain.c`, 50 attempts): the cap stays; the spine check is made before painting so a reroll is cheap.
- **DCSS**, borrowed (island-generator: `dat/des/builder/layout_cc.des`, a layout entry with a depth range and weight): the same builder is given different parameters at different depths by data rows. Our rows are keyed by stage the same way. *Rejected:* choosing among several layouts per depth; the reef has one painter.
- **DCSS**, borrowed (island-generator: `dungeon.cc` `builder`, vaults off in the last tries): relaxed attempts place no drawn zone.
- **Don't Starve Together** (wiki pages read through `docs/REFERENCE_DST.md` and the project's own DST study, in our words):
  - "World Generation" (generation settings and world size): a bigger world setting makes each area bigger rather than adding areas. Borrowed: a later reef is mostly a longer island, with one more zone at most.
  - "World Generation" (a preset is mandatory tasks plus a few optional ones): borrowed: guaranteed zones plus a drawn number of optional ones per stage.
  - The study's "size islands in seconds of walking, not tiles": borrowed: the rows are judged by the tour in seconds, and the test pins seconds.
  - The study's "ramp by island index with a grace tier": borrowed: the first reef is the small one.
  - *Rejected:* any of its numbers, names or text; none is used.

## Risks / follow-ups

- **Run-bot was verified on a clean copy, not in the shared checkout.** In the checkout shared with seven other changes `test_run_bot.gd` failed with and without this change's table (other work had moved the first two islands' crossings). On an export of HEAD (3112fd5) with only this change's files laid over it, it passes 5 of 5 with no re-pin: the attentive solo player of run seed 1 wins in 2,741 game seconds (2,711 before) with reef stays of 213, 345, 189 and 373 s (201, 357, 246 and 285 before) and 8 mends. Over run seeds 1–10 the attentive solo bot wins 9 of 10 (8 of 10 without the table), median win 39.5 minutes (40.3). It must be rerun on the merged tree.
- **The seep is not on every early reef** (it is on every late one). `la-travesia`'s seep scenarios read "a reef with a cave".
- **Ambient pick-ups and creatures do not grow with the island**: a bigger reef is emptier per tile. The template's ambient entries are not staged.
- **Island 6 costs about 0.8 s** (2.7 attempts) against 0.3 s before; the pin is a mean under 2 s.
- **Swimming across the bay** of the 300° arc is a shorter way than the walk bands count; sharks make it a choice.
