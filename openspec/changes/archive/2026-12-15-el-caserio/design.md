# Design: el-caserio

## Context

See proposal.md for why. What the code holds today:

- A handmade island is an `IslandLayoutData` in `resources/islands/` (the catalog keys it by file name; subfolders are not scanned). `IslandSource.resolve` returns it as drawn for run seed 0, else dressed with its parajes (`ParajeDresser.island`, cached by `_dress_key`, made on a worker thread by `prepare`); `ParajeText` writes a dressed island as one canonical text (`base <id>`, then the legend) whose SHA-256 is the island hash, and builds it back for a client whose own dressing differs.
- Chain variants (`el-faro-apagado`, `la-cantera`, `el-hotel`) live on `ChainData.variants`: `ChainVariants.pick` draws one on its own dice (`IslandSeeds.rng_for(run_seed, index, chain.id, 0, "variant")`, a raffle of thousandths against `variant_weight`, seed 0 the standard, `pin` for tests); the variant id is the layout's `variant_id` meta and an island-text line. Its readers: `variant_of` (looks the chain up by `IslandSource.source_id`), `absent_npc_ids` (NpcKeeper), `broken_poi_ids` (PoiFittings), the landing line (`VariantWatch`), `route_rows`, and `ShelterArtData.shelter_of` (`<chain>:<variant>` first).
- The coast cay (`coast_cay.tres`, 112×76) draws the observation post as a 3×5 shaded block on the rocky point (`H`, with the nails `n`, the mirror `m`, the radio `r` and two slogans `a`/`c`), the lagoon with one drinking glyph `D` (+10 thirst, −5 after 30 s), the cache, the flotsam line, 8 driftwood, palms, the workbench, the raft site, four spawns, the raft as its one route and Ramón's cove as a rolled row (0.4, its start at (57, 28)). Its shelter art is the garita (`coast_cay` in `shelter_art.tres`), drawn by `SandbarIsland._place_shelter` over the bounding box of all its shelter cells (`shelter_block`); every handmade island has exactly one roofed block today.
- Tania stands by the hut on island 2 (`stand_by_hut`, 0.25); her text is the post's ("escondida en la garita"). El Chino stands on scrub on island 2 (0.35).
- The almendrón (`el-almendron`) is a tended carrier (starter kind SIGHTING, `almendron_varado`): on a generated island its car POI (pliers, propeller, 6 nails, 2 drums, 2 rope) is forced in only when the row is rolled, and the car waits on the water beside its start; `RouteFinds` lays every offered route's finds (a fuel jug, 4 driftwood, 2 rope, 2 drums) on any island. A handmade island rolls its `route_rows` at run time and may name a start cell per route; the start of a rolled row may name no POI (Ramón's cove).
- `EffectData.limit` (once a day, a run, a reader) is claimed through `RunRecord.claim` only by sightings; `EffectApplier` ignores it and no shipped effect sets one.

## Goals / Non-Goals

**Goals:**
- A handmade island can have a second face drawn by hand, under its own id, with the standard untouched to the byte, so the twin bars (the sandbar) can reuse it.
- The village as a different coast cay, not an easier or harder one: the post's shade and nails traded for three houses, a second brackish spring, a fuel jug and the almendrón's parts.

**Non-Goals:**
- The botija, the other balseros' camp and *La cola*, the wedding, *La balsa en la sala*.
- Bicycle tubes on the flotsam line (Duet's flotsam loot) and grapefruit in the lighthouse's old garden.
- A handmade variant that patches its standard (a few cells changed) instead of being drawn whole.

## Reference games

- **DCSS**, `maps.cc` `random_map_for_tag`, and the portal vaults in `dat/des/portals/` (`bazaar.des`, `sewer.des`: whole levels drawn by hand, `ORIENT: encompass`, several maps behind one destination, picked by `WEIGHT`, "common (20), rare (5)"). **Borrowed:** a place is one of a few hand-drawn maps under one name, picked by weight. **Rejected:** `SUBST`/`NSUBST` glyph shuffles inside one map: our drawn islands stay exactly as drawn, and the parajes already vary the far ground per run.
- **Brogue CE**, `Architect.c` `buildAMachine` and the blueprint catalog: rooms grown into a generated level from a list of features. **Rejected** for the village: the coast cay is not generated, and a blueprint's free placement would scatter the houses; the parajes, our machines, still dress its far ground.
- **Shattered Pixel Dungeon**, `CityBossLevel.build()`, `LastShopLevel.build()`: hand-made levels, the same every run. **Rejected:** one map per place is what the coast cay had.
- **DST** (wiki "Pig Village", "Set Pieces"): a village is a set piece of several houses placed together by world generation, each a shelter. **Borrowed:** the houses stand together as one drawn piece and each roof shelters. **Rejected:** inhabitants; this village is abandoned (the other balseros come later).
- **DST** (wiki "Cooking", "Sanity"): cooking turns a poor food into a better one, and some foods lift the mind a little. **Borrowed:** the roasted grapefruit is a joke dish worth a little morale. **Rejected:** a food that is a real meal: cooked fish stays the food source.

## Decisions

**D1. A variant drawn whole.** `ChainVariantData.layout` names a second `IslandLayoutData`, drawn by hand in full, that stands in the island's place. A patch (cells and glyphs over the standard) was the alternative: it would need the two legends merged and would break whenever the standard is redrawn; a whole map is how DCSS keeps its alternatives, it is read by the code every handmade island already goes through, and the village shares the coast by being drawn from it. The cost is a second file to keep in step with the standard's coast; the test that checks the village checks its counts.

**D2. Where it lives.** `resources/islands/variants/coast_cay_caserio.tres`, a subfolder the catalog does not scan: it is never a journey stop, never listed or counted, and only the coast cay's variant reaches it. Its own `id` is `coast_cay_caserio` (so a log names it), but it is always drawn under the island's id.

**D3. The draw.** `IslandLayoutData.variants` and `variant_weight` (1.0) mirror `ChainData`'s. `ChainVariants.pick` becomes a raffle over an owner id, a list and a standard weight; chains call it as before (same dice, same picks) and a handmade island calls it with its own id. Pins are by that id (`pin(&"coast_cay", &"caserio")`, `pin(&"coast_cay", &"")` for the bunker).

**D4. One drawn copy.** `ChainVariants.drawn_layout(layout, index, run_seed)` returns the island's standard, or a copy of the variant's layout with the island's `id` and the `variant_id` meta, made once per (island, variant) and kept: the dressing cache keys a layout by instance, and `prepare` hands it to a worker thread, so the copy must be the same object every time. Main thread only, like the cache.

**D5. Dressed as the standard.** The drawn copy goes through `dressed_island` like the standard: the same dice (they are seeded by the island's id), the same rules (zones, keep 5 tiles from every drawn place), so the village's far ground gets the run's parajes too. The dresser keeps the variant meta on what it makes.

**D6. The text.** `ParajeText.write` adds `variant <id>` after `base` when the layout carries one; the standard writes nothing new, so its hash is the same on every seed. `parse` reads the line, takes the base island's variant and builds from its layout, then sets the meta. An undressed drawn variant (seed 0 with a pin, or no paraje fitted) has no text, as the standard as drawn has none; every peer draws it from the same seed.

**D7. The readers.** `variant_of` looks for the chain first, then the handmade island, by `source_id`; everything that reads a variant (absent NPCs, the landing line, the shelter art key `coast_cay:caserio`) works unchanged. The names and description are the village layout's own fields (the map page reads the layout); the variant repeats them for the readers that read it.

**D8. One building per roof.** `_place_shelter` splits `shelter_block` into blocks joined side to side or corner to corner and stands one building per block, the first named `Shelter` as today, the next `Shelter2`, `Shelter3`. Every island shipped today has one block, so nothing moves. The hut shade (darkest under the roof) is chosen per variant key too, so the houses take it while the bunker keeps the post's corner-set shade.

**D9. The village as drawn.** The coast cay's rows, with the post's block turned back to rock and the village drawn on the rocky point (x 58–68, rows 21–46): three 3×3 house roofs on the point's west half (rows 23–25, 30–32, 37–39), each house's building standing on the three rows behind its roof, the well's drinking cell between the second and third, the dock cell on the bay shore by the third, and the almendrón's start on the point's east shore by the first, its parts round it. Ramón's cove keeps its cell. The lagoon stays: water is as near as on the bunker, so the comparison is the post against the village.

**D10. What it holds.** Each house: a slogan sign on its back wall and a grapefruit (`DAILY`). House 1 also the mirror and a bicycle tube; house 2 a bicycle tube; house 3 the 2 drums. The dock: 1 fuel jug. The parts: pliers, the propeller, 6 nails, 2 drums, 2 rope. They lie there whether or not the car is offered: a drawn island cannot lay a starter only when rolled, and the parts are the village's own (fishermen kept a dead car's pieces). The bunker's 4 nails go with the post; the parts' 6 replace them. Routes: the raft guaranteed, Ramón 0.4 (the standard's row), the almendrón 0.6 (`docs/ISLANDS.md`). Offered, the almendrón's finds come too (`RouteFinds`), so its care steps are met: 4 drums, 4 rope, 4 driftwood, 6 nails, the propeller, the fuel jug and the pliers.

**D11. The well.** A second cell of the layout's drinking glyph: the lagoon's water, +10 and −5 after 30 s, never dry. One drinking glyph per layout is the data's shape, and the well's water is the lagoon's ("salobre"). Its rusted well is an upright decor on the cell beside it.

**D12. Who stands there.** Tania is in the variant's `absent_npc_ids`: her text is the post's. El Chino (scrub) and Ramón (the cove) are as on the bunker.

**D13. The items.** `toronja`: FOOD, +5 hunger, −2 thirst, `cooks_into` `bistec_toronja` in 20 s, weight as the mango. `bistec_toronja`: +8 hunger, +5 morale limited to once a day. `camara_bici`: material, weight 1, stacks to 4. `camaras_de_bici`: workbench, 2 bicycle tubes and 1 resin to 1 inner tube, 30 s, known to every player from the start like the bench's basic recipes. Numbers are `docs/ITEMS.md`'s.

**D14. Limits on any effect.** `EffectApplier.apply` claims a limited effect through the session's `RunRecord` before applying it, keyed by the effect (its resource path, or its instance for an unsaved one) and the player it lands on, with the sky's day; a refused claim skips only that effect. No session (a unit test's bare body): it applies. No shipped effect sets a limit, so only the steak is limited.

**D15. Weight.** 0.5 against the standard's 1.0, as the quarry and the resort: measured, 110 of 400 seeds at island 2 draw the village (about one coast cay in four).

**D16. Art.** `casa_pescador.png` (48×48) from the family's house: walls repainted faded sea-green, the zinc roof rustier, the door an open dark doorway, a net on the side shed; `casa_pescador.tscn` as `casa_familia.tscn`. `pozo_oxidado.png` (24×24) from the lighthouse well's empty frame: the frame rust-red, the water murky. The dock is the decor `muelle`, a look on the lighthouse dock's texture. Icons for the three items. All through `tools/art` with hand sources in the fixes folder.

**D17. The run bot.** No new rule is planned: it drinks at any drinking spot, takes pick-ups, roasts nothing new, and hides under roofs from the searchlight (the houses). The bands decide whether it needs one.

**D18. Bands.** Frozen copy, `run_bot_table`, heading main, careful (`attentive --sight=11`) party 1 seeds 1–40 with the village pinned (V) and the bunker pinned (S); the veteran (`--meta=0`), four players (seeds 1–20) and the novice (V, seeds 1–20). Targets: careful 35–55%, veteran at most 65%, novice at most 15%. If the village leaves a band the bunker keeps, tune only the village's numbers (the parts' rope and drums first).

## Risks / Trade-offs

- [Two drawings of one coast] → the village file is the coast cay's rows with the point redrawn; a test checks that both have the same coast (every cell that is water in one is water in the other, outside the point).
- [Tests that ran on a real seed's coast cay] → with one coast cay in three now the village, a test that needs the bunker on a real seed pins the standard; the run bot's tests are checked seed by seed.
- [Parts always lying there] → the village holds more nails, drums and rope than the bunker even without the car; the bands measure it.
- [A client with another version] → it builds the host's village from the text, as it does any dressed island.

## Run bot and bands

**Run bot (5.1).** Careful bot (`attentive --sight=11`), party 1, the village pinned, seeds 1–3: lost to thirst, won, lost to a crab raid. Its coast cay stays ran 455, 403 and 557 s, about the bunker's; no agent stuck in a house or at the well, so no rule was added (D17 as planned).

**Bands (5.2).** Frozen copy at 98b1901a, paired by seed, the village pinned (V) against the bunker pinned (S, `--variant=coast_cay:`); 40 seeds a lane, 20 for four players and the novice.

| Lane | Village | Bunker | Sign test |
|---|---|---|---|
| careful (`attentive --sight=11`), 1 player | 22/40 (55%) | 19/40 (48%) | p 0.38 |
| veteran (`--meta=0`) | 18/40 (45%) | 24/40 (60%) | p 0.07 |
| careful, 4 players | 8/20 (40%) | 10/20 (50%) | p 0.73 |
| novice | 0/20 | | |

All in band (careful 35–55%, veteran at most 65%, novice at most 15%), so nothing is tuned (D18). Thirst stays the main loss on both. The village's coast cay stays ran about the bunker's (careful 427 s vs 414 s, veteran 164 vs 146 s) with the same lowest thirst there (29, 78). The veteran's gap is not significant and the careful lane leans the other way. One four-player village run stalled at the deadline after 13 captures: the known four-player capture loop, not the village.
