# Proposal: la-boya

## Why

`docs/ISLANDS.md` "Chain variants" gives the final approach a second face: **the buoy**, "no land at all; a weather buoy to cling to for one tide; the Miami fisherman's VHF channel is painted on it". Today every run ends its islands on the same crescent of sand. The final island is in every run, so a second face is seen often. `el-faro-apagado`, `la-cantera` and `el-hotel` let a chain's variant change its names, its signature POI and its own POIs. They cannot change how the island is painted: the docs say each variant that swaps the layout rule needs "a second generator rule behind the same chain id". The buoy is the first one, and the river mouth and the blue hole will need the same.

## What Changes

- **A variant may change the generator's numbers.** `ChainVariantData.generation_overrides` sets fields of the generator's copy of the chain, by name, after the variant's own signature, POIs and routes are applied. It can set the layout rule, the size, the land, the landing and the walk bands. A content check reports a key that names no field of the chain, or a value of the wrong type.
- **The ground a party lands on.** `ChainData.landing_terrain` (beach by default) is where the landing and the raft site may stand. Today the placer and the validator only allow beach.
- **A steel deck.** A new terrain kind, `STEEL_DECK`, is walkable, dry land: it is a stand for NPCs, a cell for POIs and a ground for fires. It is drawn on the plain layer with its own tiles, recoloured from the wreck interior's planks into grey steel plates.
- **The BUOY painter.** The layout rule `BUOY` (already in the enum, with no painter until now) paints a disc of steel deck near the middle of the grid, a one-cell skirt of shallows round it (the hull below the waterline), and deep water everywhere else. Its lee side is where the party lands.
- **La boya.** The final approach lists the variant `boya` with weight 0.5 against the standard's 1.0, so about one run in three ends its islands at a buoy. Its overrides:
  - the BUOY painter, a deck of 29 to 45 cells, landing on the deck, and walk bands sized to it;
  - no piling;
  - its signature POI is **the mast** (`mastil_de_la_boya`), in the middle of the deck: a sign with the fisherman's channel painted on it ("PESCADOR. CANAL 68...");
  - it adds **the buoy's wrack** (`resaca_de_la_boya`): six driftwood caught on the deck, the bar's six sticks in another place.
- **The same last tide.** The buoy keeps the chain's 360 s and its three flood steps. The sea climbs the deck from its rim, as it climbs the bar from its edge: the rim goes under at 180 s, all but the mast's ring at 270 s, and at 360 s the raft leaves with everyone who can board. A fire on a flooded cell goes out, as on the bar.
- **The buoy's own lines.** A variant may carry its own flood lines and weather-window hints. The buoy's talk about the swell washing over the deck, not about sand. Its name is "La boya" ("The buoy"), with its own description, and each player says one line on landing.
- **The same economy as the bar:** the same routes (the raft, the tarp sail, the Gulf Stream), the same kit for a party with no raft, and the same six sticks. Only the place changes: a crowded steel disc in open water instead of a crescent of sand in the flats.
- **Ramón** may wait on the deck as he waits on the bar, since the deck is dry ground.
- **Tests and bands.** Unit tests for the overrides, the painter, the deck and the draw. A 1-player test, offline, lands on a pinned buoy, reads the mast, and watches the deck flood and the raft leave. A host-and-client test checks that both build the same buoy and see the same flood. Bands pin the buoy against the bar.
- **Left for later:** the mast's lamp at night, the brown boobies that roost on buoys (`LORE.md`), the Miami fisherman and the VHF handset that would call him, and the river mouth and the blue hole, which can now use the same overrides.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: a chain variant's generation overrides, the landing terrain, the BUOY painter, the steel deck as ground, and the buoy variant's contents and draw.
- `weather-daynight`: the last tide's lines may come from the island's variant.
- `ui-shell`: the buoy's name, description, landing line and flood lines.
- `art-pass`: the steel deck's tiles and the mast's sign look.

## Impact

- New: `scripts/levels/generation/buoy_painter.gd`; POIs `resources/pois/mastil_de_la_boya.tres` and `resources/pois/resaca_de_la_boya.tres`; art: a steel-deck row in `assets/art/terrain/plain.png` and a block in `plain_shore.png`, and `assets/art/structures/sign_boya.png`; tests `test_la_boya.gd`, `test_la_boya_solo.gd`, `test_la_boya_net.gd`.
- Changed:
  - `data/data_enums.gd` (`STEEL_DECK` appended, so every saved terrain number stays);
  - `data/chain_data.gd` (`landing_terrain`) and `data/chain_variant_data.gd` (`generation_overrides`, flood lines);
  - `levels/generation/chain_variants.gd` (the overrides), `island_generator.gd` (the BUOY painter), `poi_placer.gd` and `island_validator.gd` (the landing terrain, the deck as land), `island_layout_writer.gd` (the deck's glyph);
  - `levels/island_layout.gd` (the deck is walkable) and `npc/npc_placement.gd` (dry ground);
  - `world/tide_keeper.gd` (the variant's flood lines) and `scenes/ui/flood_watch.gd`;
  - `assets/art/terrain/terrain_art.tres`, `assets/art/structures/structure_art.tres`;
  - `resources/chains/final_sandbar.tres` (the variant), `docs/ISLANDS.md`, `TASKS.md`, `docs/CONTENT_MANIFEST.md`, `assets/CREDITS.md`.
- The standard bar is unchanged: on every run seed that draws it, its text and island hash are as before, and a test pins this.
- Networking: nothing new is sent. The variant is in the island's text, which every peer generates the same way, and the flood steps already sync.
- Difficulty: the same food, wood, kit and time as the bar, in a smaller place with deep water a step away. Bands are measured with the buoy pinned against the bar.
