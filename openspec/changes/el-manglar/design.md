# Design: el-manglar

## Context

See proposal.md for why. `el-faro` (PR 235) made the journey's stops pools with one shipped fork (island 4: reef or lighthouse), taught the generator standing POIs (`PoiData.stands`, a `poi` line, `IslandLayout.poi_cells`) and fittings from POI data. Islands 3 to 6 are otherwise `reef_traps` cays painted by `ReefRingPainter`. The terrain enum already has `MANGROVE` and `HAMMOCK`, and some systems already read mangrove: `HiddenRules` hides a player on it in any posture, `CreatureNav` costs it 3 for land creatures, `TerrainQuery.is_brush` counts it as brush. But no island has a mangrove cell: the player's movement model walks it like sand, `IslandLayout.WALKABLE` and `PoiPlacer.LAND_TERRAIN` leave it out (so the generator could not place on it or walk across it), and the island text has no glyph for it.

`docs/ISLANDS.md` §3 describes the mangrove cay and its two variants; this change builds the maze variant (`mangrove_maze`). The croc-boss thread builds the crocodiles, the old crocodile's nest beside the skiff (its spawn rule names `mangrove_maze` and the POI `esquife_varado`) and the boss; the companions thread owns El Chino (who hides here in the doc).

## Goals / Non-Goals

**Goals:**
- Mangrove ground with its own rules: slow, hidden, shaded, never built on.
- A generated mangrove maze, valid for any run seed, with the doc's POIs that the game can already hold, and the skiff route.
- Island 3 a fork between the reef and the mangrove; every path still 6 islands.
- Bands held (careful, veteran, novice, four) with the mangrove always taken.

**Non-Goals:**
- Crocodiles, the old crocodile and its nest (the croc-boss thread), mosquito clouds (their own change: TASKS "Mosquitoes, crocodile grab, fire ants, manchineel").
- The river-mouth variant (bull sharks, the half-sunk ferry).
- El Chino's hideout, the camp ruin's texts (*El diario del Período Especial*, the envelope): neither text exists yet.
- The cooler (sealed storage) on the tour boat: no such item yet.
- A mangrove stop on island 4 (see D9).

## Reference games

- **DCSS**, `dgn-swamp.cc` (`_swamp_slushy_patches`, `_swamp_feature_for_height`, `dgn_build_swamp_level`): a swamp level is a height field of random patches dropped on a fuzzed grid, smoothed, then cut into bands: high ground is water, the middle floor, low ground mangrove trees. **Borrowed:** the inside of the island is a smoothed patch field cut into bands, here by rank so the shares are exact (ponds where it lies lowest, the hammock where it lies highest, mangrove between). **Changed:** DCSS mangroves are trees that block movement; ours are ground you walk slowly through, hidden, because a co-op party must be able to follow each other and a lone player must not be walled in.
- **Brogue CE**, `Architect.c` `designLakes` and `lakeDisruptsPassability`: a lake is placed only where it does not cut the level's passable ground apart. **Borrowed** as a check, not a rule of the painter: every POI, pick-up and dry cell stays reachable from the landing on foot or wading. Our channels may split the land into bodies, because shallow water is wadeable; Brogue's lakes are not. **Rejected:** `buildABridge` (bridges over long detours): a channel is one or two tiles of wading.
- **Shattered Pixel Dungeon**, `levels/Patch.java` (`Patch.generate` with `forceFillRate`): patches grown by a cellular automaton and forced to an exact fill rate. **Borrowed:** the exact share (our rank cut does what `forceFillRate` does), so the land count of a mangrove is as exact as a reef's.
- **Don't Starve Together**, wiki "Turfs (DST)": some ground changes walking speed (cobblestones and brick flooring faster, sticky webbing slower). **Borrowed:** speed as a property of the ground under the player, read by the movement rules every peer runs.
- **DST**, wiki "Great Tree Trunk" (the Waterlogged biome's canopy): the canopy over the trunks keeps wildfires off, cuts the rain's wetness, blocks lightning and reduces overheating. **Borrowed:** the mangrove's canopy is shade from the sun (heat falls as under a roof). **Changed:** it keeps no rain off (a roof does), so the soak and the squall still reach a party hiding in the roots.
- **DST**, wiki "Waterlogged (Biome)": a sea biome of giant trees that boats steer between, its hazards the creatures that live there. **Borrowed:** the maze is crossed by water as much as by land (channels into ponds), and its danger is its creatures (left to the croc-boss thread), not the ground.

## Decisions

### D1. Mangrove ground

The movement rules (`MovementModel.step`) scale the player's speed on a `MANGROVE` cell by 0.5 on land (walk 2 tiles/s, run 3, crouch 1, crawl 0.5); energy per second is unchanged, so a run through the roots costs twice the energy per tile. Every peer runs the same rules on the same terrain, so a client's prediction matches the host. `GridTerrain.is_shaded` is true on a mangrove cell (the canopy: heat falls, no sunstroke builds), `is_roofed` stays false (rain, the soak and the squall's smoke rules are a roof's). Nothing is built on the roots: `SitePlacer` (`ground_fits`, `free_cell`) refuses mangrove for any recipe without its own terrain list (the drying line, the open trap, the fire), and the recipes that list their ground (the small fire, the still, the rain catcher, the shovel pit) never list mangrove. `HAMMOCK` is dry ground at full speed, in no shade, and those four recipes list it: the hammock is the key's one dry campsite inland. Both join `IslandLayout.WALKABLE` (reachability, spawns, places) and `PoiPlacer.LAND_TERRAIN`; `NpcPlacement`'s dry ground gains the hammock only, so people stand on sand or the hammock, never in the roots. **Why:** ISLANDS §3 "slow movement, hidden from searchlights standing or crouching, no sun"; "Only dry campsite" for the hammock.

### D2. Walk times count the roots

`IslandGrid.chamfer_walk` reads its mask as a cost: 0 cannot walk, 1 walks at full speed, 2 at half (a step's 2 or 3 half-tiles are multiplied by the cell stepped onto). `IslandGrid.walk_costs(terrain)` builds the mask (mangrove 2, every other walkable ground 1). The generator, the validator and the playground use it. A reef has no mangrove, so its mask, walks, placements and hashes are what they were. **Why:** a walk band in seconds must mean seconds; a hammock 20 tiles into the roots is a 10 s walk at sand speed and a 20 s walk in fact.

### D3. The painter

`MangroveMazePainter.paint(chain, land_rng, bands_rng)` returns what `ReefRingPainter.paint` returns. Integer maths only.

1. **Land.** The reef's land steps (spine heights, rank cut, clean-up), made public on `ReefRingPainter` (`land_of`, `failed`, `lee_coast_cells`) so both painters share them; the reef's own draws and results are unchanged. The mangrove's numbers make a short, fat spine: a round island.
2. **The water budget.** The rank cut takes the island's land target plus a tenth (`WATER_BUDGET_PERCENT` 10): the tenth the maze gives back to the water. The ponds take what the spit and the channels left of it, so the island ends at its target, exactly as a reef does.
3. **The spit** (`SAND_SPIT`). From the lee coast cell farthest toward the lee (west on this chain; ties: nearest the island's middle across the lee, then reading order), a strip 3 cells wide runs out to sea for 8–12 cells, its last 3 cells 2 wide. It stops short of the edge margin, so on a wide island it can be shorter than drawn.
4. **Bands.** Shallows ring the land (2 wide). Land within the shore width (2–3) of the lee coast (`lee_shore`) and the spit are beach: the dry ground no carving touches. All other land is mangrove: the red mangrove stands in the water on every coast but the lee.
5. **The patch field.** Height bumps on a 6-cell grid, each moved by up to 2 cells either way and given a height (three draws a bump, reading order); every inland cell (land past the shore band, not beach) takes its nearest bump's height, then the field is smoothed twice over the inland cells.
6. **The hammock.** Grown from the highest inland cell at least 3 from water, over such cells, highest first, in one 4-connected patch of a drawn 30–45 cells, painted `HAMMOCK`. Under 30 and the attempt is rerolled. Nothing within 3 cells of it is carved.
7. **Pond seeds.** The lowest cells a pond may take (inland, carvable, at least 2 past the shore band), each at least 12 cells (Chebyshev) from the ones before, up to 3.
8. **Channels** (`CHANNELS`). 2–3 mouths on the mangrove coast, taken in turn round the island's middle (an integer compass sweep: half-plane, then cross product), one mouth drawn in the middle half of each equal share. Each channel walks one cell a step toward its nearest pond seed, sideways on one step in three (alternating sides), 2 cells wide for its first 3 steps and 1 after, until it is beside the seed, has walked 24 steps or meets ground it may not carve (the beach, the spit, the hammock and its 3-cell ring).
9. **Ponds.** The budget left (the land over the target) is dug from the seeds, lowest cells first, about 50 cells a pond; what one pond cannot take passes to the next, and once the seeds are spent the lowest cell left starts another. Under 12 cells left to dig, or a budget that cannot all be dug, and the attempt is rerolled (so the clean-up never fills a pond and the land count is exact).
10. **The rule.** No mangrove cell touches deep water: the shallows ring and the channels and ponds are all shallow.

The painter's `land_count` counts the land after carving; the chain's `landmass_count` is 0 (the channels may part the land, the wading joins it). The suite checks six run seeds (1, 2, 3, 7, 14, 40); 200 were checked by hand (D4).

### D4. The chain

`mangrove_maze`: family mangrove, mid band, rule `MANGROVE_MAZE`, features `CHANNELS` and `SAND_SPIT`. Grid 104×84 (margin 8), 1,900–2,400 land cells (land fraction 0.21–0.28), no cell more than 18 tiles from water (a round island is fatter than a reef's ring; the ponds and channels bring the water in). Shape: length 30–44 tiles, bend 0–90°, half-width 12–16. Shallows 2, the lee shore 2–3. Landing on the lee beach, the raft site 3–8 s from it, the far end 18–40 s at mangrove speed (the roots), held by the validator on every accepted attempt. Over run seeds 1–200 at index 3: 227 attempts, no fallback, the skiff on every island; the rerolls were a hammock with no room for its POI (19), the palms (2), a cell over 18 tiles from water (5) and a starter that fit nowhere (1). No growth row and no shape deal: the same island at any index (as the lighthouse). Biome weights: mangrove 0.93, hammock 0.02, shallows 0.05 for the pond share of the inland cells.

### D5. POIs

All placed by the usual rules, five a run (four guaranteed and the signature), plus the route starters (`esquife_varado` always, the reef's `caseta_alquiler` when the board is rolled):
- `lancha_turistica` (signature, stands, `MANGROVE_EDGE`: on the roots at the water's edge): the eco-tour boat that sank, its menu board still up. Two tarps, two life vests, a bottle of rum, two inner tubes (its rings) and two ropes (its lines).
- `hamaca_dura` (stands, anchored on the hammock): hardwood trees with an old hanging hammock between two of them. Two hardwood, two dry grass, one rope, all on the hammock.
- `cangrejal` (stands, flat, anchored on the roots): the crab mounds. Two raw crabs, back each night.
- `ostionera` (`MANGROVE_EDGE`): four oysters on the roots beside the water.
- `palm_grove` (the reef's, on the beach): the spit's coconut palms.

With the beach's driftwood (4) and the roots' (3), a lone player has a whole raft (6 driftwood, 2 tubes, 3 rope). **Why:** ISLANDS §3's table, less what does not exist yet; the palms because a run reaching island 3 must find water, and the doc's "fresh water 0" holds (the coconuts are the reef's own answer too).

### D6. Channel POIs

`PoiPlacer` learns two placements the enum already names: `CHANNEL` (a land cell beside shallows that are more than 3 cells from the outer sea, so inside a channel or pond) and `MANGROVE_EDGE` (a mangrove cell beside shallows). **Why:** the skiff lies in a channel and the oysters grow on the roots at the water.

### D7. The skiff

`routes/esquife.tres`, modelled on the launch (`wreck_repair`): a SIGHTING carrier (the skiff on its side) on the water beside its starter POI `esquife_varado` (placement `CHANNEL`, anchored on the roots: `IslandRoutes.shore_water_cell` takes the nearest water cell with a land neighbour, which beside a channel anchor is the channel's). Bail it (10 s hold), then care steps, one per use, by any player: 6 nails, 2 resin, an oar or a fuel drum; the island lays the parts (6 nails, 2 resin, a fuel drum). Everyone within 6 tiles boards; BOAT 160 (a smaller boat than the launch's 200), not beached, 60–75 s; threats, sharks and the squall ×0.5; gone after one trip. The chain offers it always, beside the raft, and its starter is guaranteed and required: `PoiPlacer` now fails an attempt that cannot place a guaranteed, required starter (before, a missed starter only dropped its route), so the croc-boss thread's nest always has its skiff. **Why:** ISLANDS §3 "The repairable boat … needs nails ×6, resin ×2, oars or fuel", and the croc-boss thread anchors the nest on its starter POI, so it must be there every run.

### D8. Threats

Land crabs come to the beach at night (the land crab's rule gains the mangrove family; they already come to sandbar, coast, reef and lighthouse beaches). The mid-band patrol rule already names the mangrove family (30% a run), and the canopy hides a player in any posture, so a patrol finds the party only on the beach, the spit, the hammock or in the water: ISLANDS' "patrols only at the spit" by cover, with no new rule. No sharks, morays, barracudas or jellyfish come into the channels (none of their rules names the mangrove).

### D9. The fork

`journey.tres` stop 3 holds `reef_traps` and `mangrove_maze`, equal weights, both offered; the party turns the post on the coast cay. Island 4 stays the reef or the lighthouse. The second act's name, "El arrecife" ("The reef"), becomes "Los cayos" ("The keys"): it now opens on a reef or a mangrove. **Why:** a pool holds no memory of the heading behind it, so a mangrove on both 3 and 4 could repeat; until a pool can skip a chain already visited, the mangrove is island 3's alone (ISLANDS' graph lists it on 4 too).

### D10. Art

Own work, hand-drawn and rimmed by the builders (`tools/art/structures.py`, `tools/art/creatures.py`; licence blocks in both `License.txt`):
- decor (`decor_art.tres`): the sunk tour boat `lancha_turistica` (48×32, upright), the hammock's trees and hanging hammock `hamaca_dura` (48×32, upright), the crab mounds `cangrejal` (32×16, flat) and the stranded skiff `esquife_varado` (32×16, flat);
- the skiff's sighting sheet `creatures/esquife.png` (6 frames of 48×32: capsized, bailed, mended, two each; `sighting_art.tres` route frames), drawn with its own black outline and water strip like the launch's wreck;
- the skiff's crossing deck `structures/esquife_deck.png` (3 frames of 64×32: whole, worn, breaking; `structure_art.tres` route decks).
Every feature is at least 3 px thick, because the builder's rim turns edge pixels into outline. Mangrove and hammock ground use their terrain tiles.

### D11. The run bot

The bot walks the roots at their speed (its body runs the same rules) and weighs a mangrove cell 2 in its own land walk (`_land`), so its errands plan for the roots. Headings may join choices with `+`, first that applies wins: `--heading=mangrove_maze+main` takes the mangrove where it is offered and the main line elsewhere. The bot leaves every island by raft, as before (it repairs no boat route); the skiff is covered by the solo and two-peer tests.

## Risks / Trade-offs

- **Shade on most of an island.** Heat stops mattering inside the roots. That is the doc's mangrove, and the roots are paid for in walking time on an island whose stay clock (el-norte) runs.
- **Slow ground and the bands.** A slower island lengthens every errand; the bands are measured with the mangrove always taken.
- **Land split by channels.** The validator's landmass count is off for this chain; reachability over wading water replaces it.
- **The act name.** Tests or text that read "El arrecife" as act 2's name change with it.

## Bands

Measured on main 04f362ea plus this change (run bot, `--heading=main`, the reef at 3, against `--heading=mangrove_maze+main`, the mangrove always taken at 3 and the main line after it), the same seeds both ways; careful = `--policies=attentive --sight=11`.

| Lane | Seeds | Mangrove at 3 | Reef at 3 | Seeds only the mangrove wins / only the reef | Sign test |
| --- | --- | --- | --- | --- | --- |
| Careful, solo | 1–40 | 21 | 24 | 5 / 8 | p 0.58 |
| Careful, solo, no still (`--water=0`) | 1–40 | 21 | 17 | 11 / 7 | p 0.48 |
| Veteran (`--meta=0`), solo | 1–40 | 21 | 18 | 8 / 5 | p 0.58 |
| Novice, solo | 1–20 | 0 | (main: 0 of 20) | | |
| Careful, four | 1–20 | 9 | 11 | 2 / 4 | p 0.69 |
| Veteran, four | 1–20 | 11 | 13 | 3 / 5 | p 0.73 |

No lane moves beyond chance, and every lane holds its band with the mangrove always taken: careful 53% (35–55%), veteran 53% solo and 55% four (at most 65%), novice 0% (at most 15%). The losses are thirst as on the reef (14 of 19 careful solo losses); the roots' slower errands cost no more runs than the reef's sharks and morays. No tuning.
