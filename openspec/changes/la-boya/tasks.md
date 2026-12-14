## 1. A variant that paints its own island

- [x] 1.1 `ChainVariantData.generation_overrides` (design D1): `changes_generation()` counts them; `ChainVariants.generating` sets each on the copy last and reports one that did not take; `ContentValidator` reports a key that is no stored `ChainData` property or a value of another type.
- [x] 1.2 `ChainData.landing_terrain` (D2, default beach): the placer's landing and raft site and the validator's landing check read it.
- [x] 1.3 `DataEnums.Terrain.STEEL_DECK` appended (D3); joins `IslandLayout.WALKABLE`, `PoiPlacer.LAND_TERRAIN`, `IslandValidator.LAND`, `NpcPlacement.DRY`; glyph `_` in `IslandLayoutWriter.EXTRA_TERRAIN_GLYPHS`.
- [x] 1.4 The deck's tiles (D4): a recolour of the wreck interior's row and shore block into a tenth row of `plain.png` and a tenth block of `plain_shore.png`; `terrain_art.tres` `layer_of` and `plain_row`; credits.
- [x] 1.5 `BuoyPainter` (D5) and its row in `IslandGenerator.PAINTERS`.

## 2. The buoy

- [x] 2.1 POIs `mastil_de_la_boya` (the mast: a sign, look `boya`) and `resaca_de_la_boya` (6 driftwood on the deck); the mast's sign look `sign_boya.png` (16×32) in `structure_art.tres`.
- [x] 2.2 `final_sandbar.tres` lists the variant `boya` (0.5): names, description, landing line, signature, POIs, walk bands, overrides, flood lines and hints (D6, D9).
- [x] 2.3 The variant's flood lines (D8): `ChainVariantData` fields, the keeper keeps the island's variant and answers `flood_line`/`flood_hint`, `FloodWatch` asks the keeper.

## 3. Tests

- [x] 3.1 `test_la_boya.gd`: overrides reach the copy and a wrong one is reported; every shipped chain keeps beach landings and the standard bar's text and hash over 40 seeds; the deck is walkable, dry, a POI and NPC ground; the painter's disc, skirt and deep water over 200 seeds; the buoy pinned generates without fallback over 200 seeds with the mast in the middle, the wrack on the deck, no piling and the bar's routes; the draw over 400 seeds; the rings and steps of the flood on the deck; the buoy's flood lines; Ramón on the deck; a client builds the same buoy from its text.
- [x] 3.2 `test_la_boya_solo.gd` (1 player, offline, through the shell): land on a pinned buoy, the line and the map name, read the mast, the six sticks, the deck floods in three steps with the buoy's lines, the raft leaves at 360 s with the player.
- [x] 3.3 `test_la_boya_net.gd` (host and client): the same buoy (hash, deck, mast), the client sees the host's flood steps.

## 4. Run bot, bands, docs

- [x] 4.1 Run bot on a pinned buoy (seeds 1–3): lands, works the raft, boards at 360 s; a rule only if needed. (No bot rule: the generator ties the raft on the rim, design D6 "As built".)
- [x] 4.2 Bands (D11) in a frozen copy; tune the buoy only if out of band. (All in band, no tuning: design.md "Bands (4.2)".)
- [x] 4.3 Docs: `docs/ISLANDS.md` (final approach, Chain variants "Built as"), `TASKS.md`, `docs/CONTENT_MANIFEST.md` (final_buoy, the_buoy); design.md "Bands".
- [ ] 4.4 Final checks: import twice, smoke, art checks, the affected GUT batch, `openspec validate la-boya`.
