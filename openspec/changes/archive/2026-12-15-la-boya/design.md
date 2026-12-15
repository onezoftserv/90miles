# Design: la-boya

## Context

`docs/ISLANDS.md` "Chain variants" gives the final approach's Variant B: "**The buoy**: no land at all; a weather buoy to cling to for one tide; the Miami fisherman's VHF channel is painted on it". `TASKS.md` keeps it open as "the buoy as a variant with POIs of its own".

The final approach is the generated chain `final_sandbar` (`las-noventa-millas`): island 6 of every run, the TIDAL_SANDBAR painter, a crescent of 140 to 200 sand cells in 6 to 8 tiles of flats, the wrack line's six driftwood (`resaca_del_banco`), the piling on half the bars (`el_pilote`), and three guaranteed routes (the raft, the tarp sail, the Gulf Stream). Its last tide (`TideKeeper` bar mode) floods the sand by rings at 180, 270 and 360 s of the host's clock, and at 360 s the raft leaves with everyone who can board. A party that lands with no raft finds the chain's `raftless_kit` (2 inner tubes, 6 rope, 6 driftwood) in the raft site.

What a chain variant can change today (`ChainVariantData`, `ChainVariants.generating`): names and lore, absent NPCs, broken fittings, a landing line, its own signature POI and walk bands (`la-cantera`), its own POIs and route rows (`el-hotel`). A hand-drawn island's variant can be a whole second drawing (`el-caserio`). A generated chain's variant cannot change how the island is painted. `ChainData.LayoutRule.BUOY` has been in the enum since `island-generator`, with no painter.

## Goals / Non-Goals

**Goals:** a variant that sets the generator's numbers (the layout rule among them); a ground to land on other than beach; a steel deck terrain with its own tiles; the BUOY painter; the buoy variant with its mast (the painted channel) and its wrack; the last tide on the deck with the buoy's own lines; name, description and landing line; tests (unit, solo, co-op); bands.

**Non-goals:** the mast's lamp at night (a fixed light is a change to `scripts/light`); the brown boobies roosting on the buoy (a creature); the Miami fisherman and the VHF handset that would call him; any change to the bar's economy, routes or time; the river mouth and the blue hole (they will use the overrides).

## Reference games

- **DCSS** (`dgn-shoals.cc`, `_shoals_apply_tide`, `_shoals_apply_tide_at`): the Shoals' tide rises and falls over the level, turning floor to shallow water and shallow to deep by each cell's height. **Borrowed** (already, by the bar): the sea climbs the ground ring by ring, by each cell's distance to the water. **Here:** the deck is a disc, so its rings are concentric and the last dry cells are the mast's.
- **Shattered Pixel Dungeon** (`levels/rooms/standard/CircleBasinRoom.java`, `paint`: `Painter.fillEllipse` paints the floor as an ellipse round a basin and sets a wall at the centre of its 3×3 middle): **Borrowed:** the island is a painted disc with a solid post at its middle (the mast), every cell of the disc a step from the post. **Rejected:** the bridges across a chasm; the buoy has one body of ground.
- **Brogue CE** (`Time.c`, `applyInstantTileEffectsToCreature`: a player in deep water may drop a random unequipped item, which floats away): **Rejected:** losing items to deep water would change every island's swimming, and the bar's flood already ends the stay; on the buoy the deep water a step from the deck costs energy as anywhere else.
- **Don't Starve Together** (wiki "Waves": big waves come more often as night falls and with the full moon, and hit a boat whatever its heading; wiki "Drowning": a player who falls in the ocean is washed to the nearest coast, losing health, hunger, sanity and some of what they carry): **Borrowed:** the steps of the last tide are told as the swell growing over the buoy's deck, not as a tide over sand. **Rejected:** washing ashore; on the buoy there is no shore, and our swimming and drowning rules stay as they are.

## Decisions

**D1. Generation overrides on a chain variant.** `ChainVariantData.generation_overrides: Dictionary[StringName, Variant]` sets fields of the generator's copy of the chain by name. `ChainVariants.generating` applies them last, after the variant's signature, POIs and routes, so an override has the final word (the buoy's `poi_count`). `changes_generation()` is true when there are any.
- **Why a dictionary of named fields:** the variant still "changes only what it lists", and any later variant that paints differently (the river mouth, the blue hole) is data only.
- **Rejected: a whole `ChainData` template for the variant.** It would hold run fields (routes, the kit, the time limit, the family) that the game reads from the catalog's chain, not from the generator's copy, so a reader could not tell which of its fields count.
- **Rejected: one typed field per overridden number.** The variant would grow with every painter.
- **The check:** `ContentValidator` reports, for each chain's variants, a key that is not a stored property of `ChainData`, or a value whose type (`typeof`) differs from the chain's own value. `generating` also reads each value back after setting it and reports one that did not take (a typed array or dictionary of other element types).

**D2. `ChainData.landing_terrain`** (default `BEACH`). `PoiPlacer._place_landing` takes the landing from cells of this terrain beside shallows on the lee coast; `_place_raft_site` takes the raft site from cells of it; `IslandValidator._check_landing` checks the landing against it. Every shipped chain keeps beach, so no island changes (seeds 1 to 40 keep their text and hash). The buoy overrides it with `STEEL_DECK`.
- **As built:** the island's text gave the landing and raft glyphs beach in its legend whatever stood there, so the buoy's landing cells read back as sand and failed the landing check. `IslandLayoutWriter.emit` now gives them the chain's landing ground (palms keep beach); every other island writes beach as before. `ArrivalScatter.beach_cells`, where riders of a wide route spread out, counts the deck as the buoy's beach. Measured: every generated chain at each index it is dealt, seeds 1 to 40 (320 islands), keeps its island hash; the only full-path change is the 11 final bars that now draw the buoy.

**D3. The steel deck terrain.** `DataEnums.Terrain.STEEL_DECK` is appended (15), so every saved number stays.
- It joins the lists of dry, walkable ground: `IslandLayout.WALKABLE`, `PoiPlacer.LAND_TERRAIN`, `IslandValidator.LAND` and `NpcPlacement.DRY`. Its glyph in the island text is `_` (`IslandLayoutWriter.EXTRA_TERRAIN_GLYPHS`).
- It stays out of `IslandLayout.LAND` (where a secret piece hides), of the palm and plant lists and of the dig rules: nothing grows on steel and nothing is buried in it.
- A fire may be lit on it: fires already allow any dry, walkable ground.
- **Rejected: the wreck interior's planks (`WRECK_INTERIOR`)** as the deck. The terrain exists, has tiles and no rules, but it is a wooden ship's deck, kept for the freighter, and a weather buoy is steel.
- **Rejected: rock under a structure sprite.** A sprite drawn over the deck would stay drawn when the flood turns its cells to shallows. Terrain tiles are redrawn from the live ground at each step, as the bar's sand is.

**D4. The deck's art.** A tenth row of `plain.png` and a tenth block of `plain_shore.png`, recoloured cell for cell from the wreck interior's row and block (the planks' shapes already fit every corner and shore mask). The plank browns become steel greys of the master palette (`#9badb7`, `#847e87`, `#696a6a`, `#595652`), with rivet dots and a few rust flecks (`#8f563b`). `terrain_art.tres`: `layer_of[15] = Plain`, `plain_row[15] = 9`. The recolour is a script run once; the art check and the art unit tests read the new row like any other.

**D5. The BUOY painter (`BuoyPainter.paint`).**
- The deck is a disc: every cell whose squared distance to the centre is at most R², where R² is one of 9, 10 or 13 whose cell count (29, 37 or 45) lies in the chain's `land_cells`, drawn by the land dice.
- The centre lies within 3 tiles of the grid's middle, picked by the land dice.
- Water within `shallows_width_tiles` (Chebyshev) of the deck is shallows, the hull's skirt; the rest is deep.
- The landing's coast is `ReefRingPainter.lee_coast_cells` (the side facing the chain's lee), as on the bar.
- It returns the same dictionary as the bar's painter. Integer maths only, as every painter: each peer paints the same buoy from the same dice.

**D6. The buoy variant (`boya`, weight 0.5).** About one final island in three, as every variant so far. On `final_sandbar.tres`:
- Its overrides (D1):
  - `layout_rule` BUOY, `landing_terrain` STEEL_DECK;
  - `land_cells` (29, 45), `land_fraction` (0.005, 0.05), `shallows_width_tiles` (1, 1);
  - `far_end_walk_s` (0.5, 4), `raft_site_walk_s` (0.25, 1) and `raft_site_beside_water` true, so the raft lies tied alongside, on the rim a few steps from the landing;
  - `rolled_poi_count` (0, 0), so no rolled POI (the piling) is drawn, and `poi_count` (2, 2).
- Its signature POI is the mast `mastil_de_la_boya`:
  - `ANY_LAND` on the deck, `anchor_min_water_tiles` 3 (the middle cell; on the widest disc one of the five middle cells), a sign with `sign_look` `boya`;
  - walk band (0.5, 4);
  - it takes the place of the chain's signature, the wrack line.
- Its own POI is the wrack `resaca_de_la_boya`: 6 driftwood on steel deck, within 4 tiles of its anchor, one a cell; walk band (0, 4).
- **Why keep the six sticks:** the bar's economy is the final island's whole balance. The kit for a party with no raft counts on the bar's six sticks for four players to finish it ("A kit for a landing with no raft"), and the buoy keeps them.
- **Why no rolled POIs:** the piling is a landmark in the bar's flats; there are no flats here.
- **As built, the raft on the rim.** The run-bot probe found the raft site a step from the landing could stand beside the mast on the smallest disc. The raft's work point, on its landward side, then fell on the mast's cell, where the sign answered E first: the bot mended for the whole tide and died of thirst (seed 2: a loss on the buoy, a win on the bar). `ChainData.raft_site_beside_water` (off on every other chain, so no raft site moves) keeps the buoy's raft site beside the shallows; its work point is then at most two cells in, never the middle. 200 pinned seeds: none closer than 2 tiles to the mast, every one on the first attempt. With it seed 2 wins on the buoy (84 s there, 103 s on the bar).
- **As built, a sign's anchor is taken.** A stick of the wrack could be laid on the mast's anchor, where the text puts the sign's glyph, and was lost from the text (five sticks on about one seed in six). `PoiPlacer._pieces` now takes a signed POI's anchor as it takes a standing one's. The only other sign, the piling's, stands in water where no stick can lie, so no island changes (the hashes above).
- **The painted channel:** "PESCADOR. CANAL 68. SI TE VES BOTA'O, LLAMA". Channel 68 is one of the channels US recreational boaters use, and no person is named.

**D7. The last tide on the deck.** Nothing changes in how the sea comes up: `TideKeeper.rings_of` gives each deck cell its distance to the water. A disc of R² 9 to 13 has rings 1 to 3, so `ring_cut` takes the rim at 180 s, rings 1 and 2 at 270 s, and the rest at 360 s, when the raft leaves. A fire on a flooded cell goes out (`_douse`).

**D8. The variant's flood lines.** `ChainVariantData` gains `flood_lines_es/en` and `flood_hints_es/en` (empty keeps the tuning's). `TideKeeper.furnish` keeps the island's variant (`ChainVariants.variant_of(layout)`). The keeper's `flood_line(step, locale)` and `flood_hint(step, locale)` read the variant's first. `FloodWatch` asks the keeper instead of the tuning. The pick is the tuning's (`TideTuning._flood_pick`, made static as `pick_flood_text`), so both read the same way.
- **Rejected: lines keyed by variant id inside `TideTuning`.** The variant is where "what this variant changes" is listed.

**D9. Text.**
- Name "La boya" / "The buoy".
- Description: "Ni un grano de arena: una boya del tiempo, grande como un cuarto, en el medio del Estrecho. Al norte, de noche, se ve el resplandor de Cayo Hueso. Una marea agarra'os a un hierro, y después a cruzar."
- Landing line: "Ni un grano de arena... Una boya en el medio del Estrecho. Agárrense, que esto es lo último antes de Cayo Hueso."
- Flood lines: the swell over the rim, then only the mast's ring dry, then the buoy under the sea, "o balsa, o agua".
- English keeps the Cuban words. The mast's sign is a fisherman's, so it is informal and contracted ("bota'o"). The libreta reads the island's name as any variant's.

**D10. The run bot needs no rule of its own** if the bands show it lands, works the raft and boards at 360 s as on the bar. It walks the deck like any ground, and the deep water a step away is water on its grid.

**D11. Bands.** Lanes with the buoy pinned (`ChainVariants.pin(&"final_sandbar", &"boya")` through the bot's variant flag) against the bar pinned, on the same seeds: careful 40, veteran 40, four players 20, novice 20. Only runs that reach island 6 differ. The bars are the buoy's numbers to tune if a lane leaves its band. Its economy is the bar's, so no tuning is expected.

**Bands (4.2).** Frozen copy of the branch at the tests' commit (9d42d703), `run_bot_table`, heading main, paired by seed, island 6 pinned to the buoy (B) and to the bar (S); 40 seeds a lane, 20 for four players and the novice.

| Lane | Buoy | Bar | Sign test |
|---|---|---|---|
| careful (`attentive --sight=11`), 1 player | 18/40 (45%) | 20/40 (50%) | p 0.50 |
| veteran (`--meta=0`) | 23/40 (58%) | 22/40 (55%) | p 1.00 |
| careful, 4 players | 8/20 (40%) | 8/20 (40%) | p 1.00 |
| novice | 0/20 | | |

All in band (careful 35–55%, veteran at most 65%, novice at most 15%), so the buoy is not tuned. Thirst stays the main loss on both. The two careful seeds lost only on the buoy (20, 38) still had a raft too loose to go when the last tide came, and after it the buoy leaves nothing to stand on: seed 20 drowned at 587 s, seed 38 died of thirst in the water at 522 s (on the bar both mended and left). That is the buoy's pressure as designed: cling for one tide and be gone. The one veteran seed won only on the buoy (17) was sent back on the bar. Every lane leaves the buoy sooner than the bar (careful 106 s against 170 s, veteran 168 against 211, four players 92 against 148), with less to gather on 29 to 45 cells, and about as thirsty (lowest thirst there 45 against 42 careful).

## Risks / Trade-offs

- [A new terrain kind touches lists all over the code] → the lists that name every dry kind are the ones `el-manglar` and `la-piedra` extended (WALKABLE, LAND_TERRAIN, the validator's LAND, NpcPlacement.DRY, the writer's glyphs). A unit test builds a buoy and walks, places and stands on the deck through each of them.
- [Overrides are untyped in the file] → the content check and the read-back in `generating` report a bad key or value. A test sets a wrong one and sees it reported.
- [Four players, a raft site, a mast and six sticks on 29 cells] → the landing takes 4 cells and the raft site 1, so at least 18 remain. Arrival scatter puts players on free deck cells. The solo and co-op tests land on the smallest disc.
- [Ramón on a crowded deck] → `NpcPlacement` keeps 3 cells from the landing and 1 from a POI; on the smallest disc that still leaves cells (tested).
