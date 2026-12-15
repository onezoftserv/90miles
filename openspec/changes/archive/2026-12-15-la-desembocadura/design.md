# Design: la-desembocadura

## Context

See proposal.md for why. The pieces this change stands on:

- `el-manglar` built the mangrove chain (`mangrove_maze`, painter `MangroveMazePainter`, layout rule `MANGROVE_MAZE`): the reef's land steps cut 10% past the land target, a sand spit, beach on the lee shore, mangrove elsewhere, a hardwood hammock on the highest inside ground, two or three wading channels from the mangrove coast to shallow ponds on the lowest ground. Everything is reached on foot or wading: channels may split the land because shallows are wadeable.
- `la-boya` added `ChainVariantData.generation_overrides`: a variant sets fields of the generator's copy of its chain, the layout rule included. `ChainData.LayoutRule` has had a `RIVER_MOUTH` slot since the island generator was written; nothing paints it.
- `DataEnums.Terrain.BRACKISH` already exists (the coast cay's lagoon): `TerrainQuery.is_water` swims it, the sea mask draws it in its own depth step, but it is not `IslandLayout.WALKABLE` (it is swum, not waded), `CreatureNav`'s water grids leave it out, and no generated island paints it.
- `creatures-ai` "Shark targeting" already specifies the bull shark: it strikes a target ALONE (no other player and no living companion within 5 tiles), a noise that reaches it sends it off for 20 s, with the scenarios that say so. `CreatureData.TargetCondition.ALONE`, `alone_radius_tiles` (5) and `CreatureCounterData.Trigger.NOISE` exist; `PatrolCircleStrike.qualifies` reads only BLEEDING and LOW_ENERGY, and no brain reads NOISE. The world event bus (`WorldEvents.noise_made`) carries every noise: swings (2 tiles), blows (5), the conch horn (15).
- `CreaturePosts` stands posted creatures on walked cells only (land and shallows); `la-jauria` gated a row on a POI.
- The run bot's grid is `IslandLayout.WALKABLE`, so it never enters brackish water.

## Goals / Non-Goals

**Goals:**
- A river mouth drawn from the mangrove chain by its overrides, valid for any run seed, with every place reached without swimming the river.
- The bull shark as plain data on the reef shark's brain, with the switches it needs (ALONE, the noise counter, a home range) read from data, so the sea-creature work can reuse them.
- The maze, the reef and every other island keep their text and hash; the reef shark behaves as before.

**Non-Goals:**
- The hardwood ferry crossing or a raft built from the launch (the launch is a POI with loot, as the eco-tour boat is).
- Brackish water as wadeable ground, drinking from the river (the coast cay's lagoon drink stays the coast cay's), fishing rules of its own (the river is water for `FoodSpots` already).
- Bull sharks anywhere but the river mouth (the lagoon of BESTIARY's "Mangrove, lagoon": the coast cay's lagoon is closed and fed by no sea).
- Crocodiles in the river (the old crocodile stays at the skiff, as on the maze).

## Reference games

- **DCSS**, `dgn-layouts.cc` `_build_river`: a river is walked across the level a column at a time, its line moving a cell up or down on one step in three and its width a cell either way on each coin flip, kept between 2 and 6; a 2-wide stretch of deep water is half shallow. **Borrowed:** the drifting line and width (here 2 to 4, two wider for the mouth's first steps). **Rejected:** crossing the whole level. Ours starts at the sea and stops short of the hammock, so it never cuts the island in two; brackish water is swum, and a lone player must always have a dry way round.
- **Brogue CE**, `Architect.c` `designLakes` / `lakeDisruptsPassability`: a lake goes only where it does not cut the level's passable ground apart. **Borrowed** as a rule of the painter: after its mouth, the river keeps 3 cells from the sea, so it can never open a second mouth, and it ends on land; the validator's walk bands (counted over land and shallows) check the rest.
- **Shattered Pixel Dungeon**, `actors/mobs/Piranha.java`: a fish that steps only on water cells (`findStep` on water and passable), notices an enemy only through water and is harmless to anyone out of it. **Borrowed:** the bull shark's patrol, chase and strike stay on the water grid, and a swimmer who climbs out is out of reach. **Rejected:** dying on land (it never leaves the water).
- **Brogue CE**, the eel (`monsterCatalog`, `MONST_RESTRICTED_TO_LIQUID`, `MONST_SUBMERGES`): strikes from deep water and submerges between attacks. **Rejected:** submerging. The bull shark's fin shows as the reef shark's does, and its rising fin is the tell a player reads.
- **Don't Starve Together**, wiki "Rockjaw": a shark of the rough ocean that bites a creature in the water for a heavy hit, swims off for a few seconds and comes back, and loses interest after a few tries that land nothing. **Borrowed:** one heavy bite, a retreat and a return, which the reef shark's machine already does (strike, retreat 4 s, circle again). **Rejected:** leaping aboard boats; our bull shark never touches a raft.
- The noise rule is not borrowed: `creatures-ai` "Shark targeting" already states it (a noise that reaches the bull shark sends it off for 20 s), and the conch horn that makes the loudest noise is already in the game.

## Decisions

### D1. The variant

`chains/mangrove_maze.tres` lists `rio`: weight 0.5 against the chain's 1.0 (about one mangrove key in three, as every second variant), named "La desembocadura" / "The river mouth", its own description and landing line, `signature_poi_id = lancha_de_pasaje` with walk band 10–45 s (the eco-tour boat's), and `generation_overrides = {layout_rule: RIVER_MOUTH}`. Nothing else is overridden: the size, land cells, walk bands, routes and guaranteed POIs are the chain's. **Why:** the river is the variant's one new idea; every other number of the maze is measured and in band.

### D2. The river painter

`RiverMouthPainter.paint(chain, land_rng, bands_rng)` returns what the maze painter returns, with `river` (1 on its cells) in place of `channels`. Integer maths only. It runs the maze painter's own steps, made callable for it (`MangroveMazePainter.lay_ground` with a 12% water budget: the land, the spit, the lee shore, the patch field, the hammock and the pond seeds; then `MangroveMazePainter.finish`: the ponds, the counts and the terrain), and replaces the channels with one river:

1. **The ground's slope.** Every inland mangrove cell (carvable and at least 3 cells from the sea) gets its step count to the hammock's ring (a breadth-first walk over inland cells, from those within 3 cells of the hammock).
2. **The mouth.** Of the carvable mangrove coast cells (land beside the sea, not beach, spit or the hammock's ring) in the half farthest from the lee (by the dot product with `-lee_facing`), those with a four-way step inland whose cell two steps in lies 12 to 48 steps from the hammock's ring may be the mouth; one is drawn, with that step. On this chain the lee is west, so the river opens on the far side from the landing beach. With no such cell the attempt is rerolled.
3. **The walk.** The mouth is cut 4 cells wide for 3 steps inland. From there the river walks downhill on the slope (to a neighbour strictly nearer the hammock's ring, straight on when it can), sidestepping on one step in three to a neighbour no farther from the ring (to alternate sides), its width drifting a cell up on one coin flip and down on another each step, kept between 2 and 4 (DCSS's drift). Every cell it cuts after the mouth is inland, so it never opens a second mouth. It stops at the ring.
4. **Islets.** A piece of land the river cut off from the island's body that touches no sea becomes river too, so nothing is left that only a swimmer reaches.
5. **Checks.** The head must come within 6 cells of the hammock, and the river may not take more than the budget minus the ponds' least (12 cells); either failure rerolls the attempt. Over 200 seeds 189 first attempts paint; 80 pinned seeds take 1.23 attempts on average (0.36 s an island) and none falls back.
6. **The ponds** take what is left, as on the maze, in shallow water. River cells are `BRACKISH`; the rest as the maze.

**Why reuse:** the maze's land, spit, hammock and ponds are tested over hundreds of seeds; the river is the only new step, so the shares, the hammock and the spit are the same as a maze's. **Why ponds stay shallow:** they may still split the roots into bodies (wading crosses them), while the river, which is swum, never does. **Why downhill:** the first walk aimed at the nearest hammock cell and stopped at the first cell it could not cut, so three attempts in four ended short of the hammock and rerolled, and some rivers were a cell or two long; the slope always leads a river that starts 12 to 48 steps out to the ring, and its length is set by where it starts. **Alternative rejected:** a river that ends in a brackish lake, or backwaters of brackish water. A brackish lake can cut a part of the island off from the landing, and each such island would be rerolled or, worse, hold pick-ups reached only by swimming.

The painter is added to `IslandGenerator`'s painter table under `RIVER_MOUTH`. The maze's steps move into callable statics with the same bodies, so the maze's islands are unchanged: over seeds 1–40 at ten stops (400 islands, the maze at island 3 among them) every generator hash is the same as before, and the islands' full hashes differ only on the 10 seeds that draw the river mouth.

### D3. Brackish water in the island's text

`IslandLayoutWriter.EXTRA_TERRAIN_GLYPHS` gains `BRACKISH: "("`, written in the legend only when the island has brackish water (as mangrove and cliff ground), so the maze, every reef and every other generated island keep their text and hash. **Why "(":** it is outside the writer's item pool and the fixed glyphs, and a dressed reef (whose dresser alphabet uses it) never has brackish water.

### D4. Brackish water's edge

`PoiPlacer._placement_fits`: `LAGOON_EDGE` (an enum slot never painted until now) is a land cell orthogonally beside brackish water. `CHANNEL` takes brackish water as well as shallows for its inner water (more than `CHANNEL_FROM_SEA` from deep water). `MANGROVE_EDGE` stays shallows only: the oysters' pieces are laid beside shallows, and the coast's mangrove always has them. An island with no brackish water places exactly as before.

### D5. The skiff's carrier on the river

`IslandRoutes.shore_water_cell` takes the water kinds it may use (deep and shallows by default). `place_sightings` passes brackish water as well for a route placed from its starter POI's cell (the skiff, the ghost net, the haul-out); the others (the dolphins, the fishing boat) keep sea water. A starter beside the river so gets its carrier beside it, on the river; on the reefs and the maze nothing changes (no brackish water).

### D6. Creatures swim brackish water

`CreatureNav._water_open` opens brackish cells as it opens deep and shallow ones (with the same shore margin). The land grid is unchanged. The coast cay's lagoon is the only other brackish water and is closed by land, so no sea creature can reach it.

### D7. Posts in the water

`CreaturePosts._free` also offers, for a rule whose terrains include water that is never walked (brackish or deep) and that is posted round a POI, the cells of those terrains within `near_tiles` of the POI, at least `min_landing_tiles` (Chebyshev) from the landing. Every shipped row lists land only, so their candidates, and every post they stand, are unchanged. The bull shark's row is the last of the table (2 posts, brackish, within 12 of `lancha_de_pasaje`, `chain_ids` the mangrove, from island 2, chance 1). `first_island_index` counts from 1: the shipped journey reaches the mangrove at island 3 and the tests' short line at island 2, and the launch, which only the river mouth has, gates the row anyway.

### D8. The bull shark's numbers

`creatures/tiburon_toro.tres`, behaviour `PATROL_CIRCLE_STRIKE`: health 70 (a heavier shark than the reef's 60), speed 4 (BESTIARY), damage 30 and bleeding (BESTIARY; `CreatureWorld.strike` bleeds as for the reef shark), cooldown 1 s, windup 1 s (the fin), domains shallow and deep, shore margin 0 (it comes up to the bank: in a river 2–4 cells wide any margin leaves no water), circle 4–7 s (shorter than the reef's 6–10 s: a river's bank is never more than 2 cells away), retreat 4 s, strike conditions BLEEDING, LOW_ENERGY and ALONE (radius 5), hearing 8, leash 14, give-up 1.5 s, home range (`prowl_tiles`) 14. Counters: NOISE → FLEE 20 s; a spear hit in its tell → FLEE 15 s (the reef shark's nose); the sleeping bait → SLEEP 45 s within 4 tiles (the reef shark's). Its stir (it wakes only when asleep) and its sleep (0.6 to sleep again, at least 10 s) are the reef shark's. Loot 3 raw fish. Its sounds are the reef shark's.

### D9. The reef shark's brain reads the switches

`PatrolCircleStrike`:
- `qualifies(body, data, world)` holds ALONE when `world` counts no company within `alone_radius_tiles` of `body` (D10). Without a world (the crossing's caller) ALONE never holds; no crossing creature names it.
- **Noise.** On its first tick a creature whose data has a NOISE → FLEE counter connects to `world.events.noise_made`. A noise whose position lies within its radius of the creature sends it into LEAVE for the counter's duration, swimming away from the noise, its windup cleared and its chase ended, and it picks no target until the time is up. A noise heard while already scared starts the time again.
- **Home range.** With `prowl_tiles` above 0, a patrol goal is drawn round the creature's post (`nest`) within `prowl_tiles`, not round where it swims. The reef shark has 0 and draws as before.
- **Water it can swim.** With a home range, a target and a patrol goal must also lie in water joined to where it swims (`CreatureNav.joined(margin, from, to)`), so a pond's wader or a swimmer beyond the bank is out of its reach and its patrol never aims across land. `joined` reads a flood fill of the water grid for that margin, built on the first ask and dropped whenever the tide changes a cell. **Why a fill, not a path search:** a search that fails explores the whole sea before it gives up, every tick a wader stays in hearing; the fill answers each ask at once.

**Why switches on the shared brain:** the spec's targeting is the reef shark's machine with a different test; a second brain would copy 260 lines. The reef shark's data names none of the switches, so its behaviour, and every test of it, stays.

### D10. Company round a swimmer

`CreatureWorld.company_near(body, radius_tiles) -> int`: the other living players (`players()`) and the living companion bodies of the session (group `party_companions`, `alive` true) within the radius. Host only, as the brain is.

### D11. Seen and drawn

- The album line, codex and hint are the creature's data; the libreta note (`apuntes.tres`, last row) marks the shark while it circles (`mark_states` CIRCLE), perk "Marca al toro que te está dando vueltas".
- The sheet is the reef shark's recoloured by `tools/art/creatures.py` from a hand-drawn base (`tools/art/fixes/creatures/tiburon_toro.png`): a stockier grey-brown body, a blunt snout, a pale belly; the reef shark's frames and states.
- The launch (`lancha_de_pasaje.png`, 48×32, upright decor): a white passenger launch with a blue stripe and roof, three cabin windows, an orange life ring, a steel door and a bow rail, run aground stern first on a mud bank with its bow in the brown water, mud up its stern half. Hand-drawn in `tools/art/fixes/structures/`, rimmed by `tools/art/structures.py`, a look in `decor_art.tres`.

### D12. The run bot

The bot's grid already makes brackish water solid, so it walks round the river's head and never swims it. For the coastal water at the mouth: a bull shark circling the agent (`PatrolCircleStrike.circles(body)`) sends the agent, on every policy but the novice and the idle bot, at a run to the nearest dry cell (the task `bank`), as an attentive player gets out; on dry ground it chooses its errand anew. A `RUNBOT bull` line counts per run the bull sharks that stood, the circles they began on a bot, their strikes (`PatrolCircleStrike.strikes`) and the bots' runs for land. **Why no more:** the river is a wall for the bot, which is what a careful player makes of it; the bands measure whether the longer walks round it cost runs.

### D13. Bands

In a frozen copy: `--heading=mangrove_maze+main` (the mangrove always taken at island 3) with `--variant=mangrove_maze:rio` against `--variant=mangrove_maze:`, the same seeds both ways: careful solo 1–40, veteran (`--meta=0`) solo 1–40, careful four 1–20, novice 1–20. Tune the river mouth only if a lane leaves its band (careful 35–55%, veteran at most 65%, novice at most 15%, four 35–55%).

**Bands (measured).** Frozen copy of the branch at the tests' commit (2d642512), `run_bot_table`, paired by seed, the river mouth (R) against the maze (M):

| Lane | River mouth | Maze | Sign test |
|---|---|---|---|
| careful (`attentive --sight=11`), 1 player | 24/40 (60%) | 23/40 (58%) | p 1.00 |
| veteran (`--meta=0`) | 23/40 (58%) | 22/40 (55%) | p 1.00 |
| careful, 4 players | 8/20 (40%) | 9/20 (45%) | p 1.00 |
| novice | 0/20 | 0/20 | |

Every lane reached the mangrove on 36 of 40 runs or more. The careful and veteran bots met no circle (they walk round the river); the four-player party was circled once and got out; the novice was circled 6 times and struck 6 times, and one novice run ended in a bull shark's jaws. The careful lane is a run over 55% on both islands: the mangrove heading's own number, well inside the noise of 40 runs, and the river does not move it, so nothing was tuned.

## Risks / Trade-offs

- [A river that rerolls too often] → the checks fail only on a short river or one too big for the budget; the 200-seed test counts fallbacks (none allowed) and the attempts are logged.
- [A noise listener left connected after the creature is freed] → the handler checks the creature is valid; the connection is made with the brain's callable, freed with the brain.
- [Brackish water in the creature grid moves another island's creature] → only the coast cay's closed lagoon has brackish water; its tests run in the affected batch.
- [The skiff's carrier on the river is unreachable for boarding] → its anchor is on the bank beside it, as on the maze; the solo test boards it from the bank.
- [The bot never meets a bull shark] → expected (D12); the unit, solo and co-op tests exercise the shark directly.
