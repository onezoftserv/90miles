# Design: los-parajes

## D1. What was wrong (measured 2026-12-12 on main 8edb713)

- `islas-grandes` added land and brush to the two handmade islands and, on purpose, nothing else. Rendered with `capture_journey` (seed 1), the sandbar's north-east arm and south-east hook and the coast cay's east hook are bare dune with a few brush clumps.
- Empty ground, as the share of land reached on foot farther than 10 steps of walking from anything standing (palm, tide pool, roof, drink spot, spawn, workbench, raft site, pick-up, sign, decor): sandbar 41.3%, coast cay 48.2%.
- The run seed is random (`GameShell._roll_seed`: `randi()`), but `IslandSource.resolve` returns a handmade layout unchanged, so islands 1 and 2 are the same on every run. Every keeper that rolls things on an island after it is built (buried caches, heavy loads, food spots, route finds, the tide, the manual, Ánimo places, nests, the trail) seeds from the layout's rows (`BuriedCaches.layout_seed`), so they were the same every run too.

## D2. Dress the drawn island; never redraw it

The handmade islands are tuned by hand and pinned by many tests (patrol loop, searchlight over the raft site, crab beach groups, walks from the solo spawn). So the island stays as drawn where anything stands: every glyph that is not bare ground keeps its cell, and the ground within `keep_tiles` (5) of each is never repainted, carved or built on. Only the far, empty ground changes. Because the dressed rows differ per seed, every row-seeded keeper rolls differently too, at no extra cost: the whole island varies, not only the parajes.

The dressed layout is a new `IslandLayoutData` (the base is never touched): a shallow copy of the base whose rows are rewritten and whose legend grows with the glyphs the parajes need (unchanged cells keep their base glyph; a changed bare cell reuses the base's glyph for that ground; every distinct piece gets a new glyph from a fixed alphabet).

## D3. Zones, then a paraje per zone

1. **Zones.** 3 or 4 (`zones`), each a spot drawn by weight among land cells reached on foot from the solo spawn, at least `empty_tiles` (10) steps from anything standing, at least `apart_tiles` (12) tiles from earlier parajes and 3 from the grid edge. A cell weighs 1 plus its steps past `empty_tiles`, so the emptiest ground is likeliest but positions still vary from seed to seed. "Anything standing" includes the parajes already laid, so later zones spread out.
2. **A paraje.** Among the parajes that name this layout, those with a site near the spot (within `site_tiles`, 6) whose ground and distance to water suit them; one drawn by weight (thousandths, integer); up to 4 tries per zone.
3. **Laying it**, from its own stream: the coast change (a spit grown from the nearest shore, tapering, never within 2 tiles of other land; or a cove of shallows bitten into the shore), the ground patch (grown cell by cell over the ground it may cover), a ring of shallows round any new land, the landmark on the site, the roof's shade (never on rock: shaded rock reads as a cave, `TideBand.cave_cells`), marks, the trail to the water, tide pools, the sign, the loot and the creatures.
4. **The check.** Every piece laid, and every place drawn that was reached on foot before, is still reached; otherwise everything the paraje did is put back and the next pick is tried.

Numbers chosen with the probe over 60 seeds: 3 or 4 parajes on every seed of both islands; every paraje kind laid; 60 different islands of each; empty ground down to 15.3% (sandbar) and 17.5% (coast cay). Zones of exactly 3 left 16-22%; exactly 4 left 12-16% but laid 4 of the sandbar's 5 kinds nearly every run (little variety in *which* places), so 3 or 4.

The raft for sale weighs 0.3 (the others 1): it is laid on about 40% of sandbars and 25% of coast cays over 60 seeds. `docs/ISLANDS.md` asked for 20% and 25%; the sandbar's share is higher because it rolls from fewer kinds. Kept: it is salvage that speeds the raft without replacing it, and the bot measure (D8) shows no jump.

## D4. Determinism

Every draw is `IslandSeeds.rng_for(run_seed, index, layout id, zone, stage)` (SHA-256, never `hash()`), integer arithmetic only, every list walked in reading order; `test_island_seeds` checks the generation folder for `hash(`, `randf` and the trig functions. `ParajeText` writes the dressed layout as one canonical text (rows, the base's id, then every legend field the dressing may change, sorted); its SHA-256 is the island hash and the art key (`IslandSource.art_key`), so tile variants vary with it.

## D5. Seed 0 keeps the island as drawn

Tests and the dev scenes that build the sandbar directly see it as drawn, and shell tests can ask for it with a seed of 0. The shell never rolls 0 (a `randi()` of 0 becomes 1).

## D6. Co-op

- **Travel and the world state** carry the dressed island's hash as they carry a reef's; `CoopSession.is_travel` accepts a handmade layout with an empty hash, or, when it has parajes rules, a well-formed one. A host that sends an empty hash (seed 0) is followed as drawn.
- **The first island.** A client builds its run before it knows the seed, so it builds the sandbar as drawn; `IslandTravel.follow` now also reloads when the host's hash is not the island's own, which rebuilds the host's sandbar when the run begins (the same path a late joiner takes onto a later island). Pick-ups and creatures are the host's and are untouched by the reload.
- **A mismatched client** (another version) asks the host once, as for a reef: `request_island` serves dressed islands too (`has_island_text`), and `IslandSource.layout_from_text` reads either text (`ParajeText.is_dressed_text`). `ParajeText.parse` refuses a base that is not a dressable layout, rows over 128 or of uneven length, any glyph that is a space, quote or backslash, an unknown line, and any text whose island reads with problems. The text is about 11-14 KB, under `MAX_ISLAND_TEXT`.
- **Creatures** a layout stands (`creature_glyphs`, read as `IslandLayout.creature_posts`) are spawned by the host with the island's other posts (`CreaturePosts.place`) and kept clear by the rolled ones (`RaidDirector._taken`).

## D7. The shelter stays on the hut

`IslandLayout.hut_cells` is every shaded cell, and `SandbarIsland._place_shelter` stood the hut art over their bounding box, so a camp's roof dragged the sandbar's hut out to sea in the first render. Now a layout may name the shade glyphs its shelter art stands over (`IslandLayout.SHELTER_META`, read as `shelter_cells`); a dressed layout names its base's. The camp's roof cells stay in `hut_cells`: rest under them is resting under a roof (`RestKeeper`).

## D8. Difficulty

Targets from the rebalance pass: careful nothing carried 35-55%, veteran at most 65%, novice nothing at most 15%. Measured on the same code with dressing on and off (`--set=res://resources/islands/<id>.tres:parajes/zones=Vector2i(0,0)` lays no paraje, so the island is the one drawn), seeds 1-20:

| Policy | dressed | as drawn |
| --- | --- | --- |
| Careful solo (attentive, sight 11) | 9 | 9 |
| Careful four | 7 | 6 |
| Novice solo | 0 | 0 |
| Veteran solo (`--meta=0`) | 10 | 8 |

Every swing is inside the noise (sd about 2 wins of 20). The dressed sandbar holds a careful player longer (first stay 550-700 s against 548 s: there is more to pick up) and the coast cay shorter (350-480 s against about 520 s: they arrive carrying more), and lowest thirst on islands 1-2 drops by about 3 points; later islands are unchanged. The novice gets one island further at the median (5 against 4) without winning. Nothing was tuned.

## D9. Reference games

- **Don't Starve Together** (wiki pages "World Generation", "Set Pieces", "Spawn Biome", "Biomes"). Borrowed: the world is rooms, each with its ground, contents and odds, and set pieces are dropped into them (a failed survivor's camp is the model for the camp of the ones who left); the start area is always familiar, which is why the island's own places stay exactly as drawn. Rejected: rebuilding the whole map from rooms each run, because the two first islands are tuned by hand (patrol loop, searchlight, crab beaches) and pinned by tests.
- **Brogue CE** (`src/brogue/Architect.c`: `addMachines`, `buildAMachine`, `runAutogenerators`, `designLakes`). Borrowed: a machine is a blueprint of features laid round an origin and refused when it would cut off passable ground (`BP_TREAT_AS_BLOCKING`): our check that every piece and every place drawn stays reachable, with everything put back otherwise; flavour features scattered after the layout (`runAutogenerators`); terrain grown as a blob (`designLakes`) for the ground patches. Rejected: machines with keys and altars (a paraje is a place, not a puzzle).
- **Shattered Pixel Dungeon** (`levels/rooms/standard/StandardRoom.java`, `levels/rooms/special/SpecialRoom.java`, `levels/painters/Painter.java`). Borrowed: choose the room kind first, by weight among those that fit, then paint it. Rejected: SPD's rooms are rectangles joined by doors; our parajes are blobs on open sand.
- **DCSS** (`dungeon.cc`: `_place_minivaults`; `dat/des/`). Borrowed: handmade minivaults placed on a level without touching what the level already holds, each placement checked and given up quietly when it does not fit. Rejected: DCSS's vault language; a paraje is a plain data file.

Ideas and structure only; no code, data or text from any of them.

## D10. What is left

- The coast cay's raft-for-sale share (about 25%) and the sandbar's (about 40%) differ from the doc's 20%/25%; a per-layout weight would fix it if the playtest says so.
- More paraje kinds would vary *which* places appear more; the content type makes each a data file.
- The reefs (islands 3-6) already vary per run; their far arms were filled by `brazos-lejanos`. Not touched here, nor the ghost net.
