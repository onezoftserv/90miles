# Proposal: el-caserio

## Why

`docs/ISLANDS.md` "Chain variants" gives the coast cay a second face: **the village**, three abandoned fishermen's houses, a rusted brackish well and a dock (its POI table adds the grapefruit, the bicycle tubes, the drums, the dock's fuel jug and the almendrón behind the houses, rolled at 0.6). Today every coast cay is the bunker. The variant layer (`el-faro-apagado`, `la-cantera`, `el-hotel`) only works on generated chains: the coast cay is drawn by hand (`islands/coast_cay.tres`), so no variant can be drawn for it, and the island scene draws one building over all of an island's roofs. `TASKS.md` still lists the almendrón's "coast-village variant once that island exists", and three of its items (`toronja`, `bistec_toronja`, `camara_bici`, content-batch-11) have no source to exist in.

## What Changes

- **A handmade island may have variants drawn whole.** `IslandLayoutData` gains `variants` and `variant_weight`, like a chain's. `ChainVariantData` gains `layout`: a second hand-drawn layout that stands in the island's place under the island's own id. The draw is the chain variants' raffle on the same dice (the island's id, its index and the run seed; run seed 0 is always the standard; tests pin it the same way). The drawn layout is then dressed with parajes as the standard is. A dressed island's text names its variant in a `variant` line after `base`, so a client builds the same island from the host's text; a standard island's text and hash do not change. The readers of a variant (names, absent NPCs, the landing line, the shelter art) find a handmade island's variant as they find a chain's.
- **One building per roof.** On an island whose shelter art stands over several separate roofed blocks, the island scene stands one building over each block (today every handmade island has one block, so nothing else moves).
- **El caserío.** The coast cay lists the variant `caserio` with weight 0.5 against the standard's 1.0, about one coast cay in three. Its layout is the coast cay's own coast, lagoon, dunes, landing, workbench, raft site, palms, cache, flotsam and driftwood, with the observation post gone from the rocky point and the village drawn there instead: three fishermen's houses (each a 3×3 roof, the island's shelter and hiding places, a wall slogan with a reply written under it, a grapefruit that comes back each dawn; two bicycle tubes, two drums and the signal mirror between them), the rusted well (a drinking spot with the lagoon's brackish water), the dock on the bay (a fuel jug) and, behind the houses on the east shore, the almendrón's parts (pliers, the propeller, 6 nails, 2 drums, 2 rope) and its route, rolled at 0.6 beside the raft and Ramón's cove. Named "El caserío" ("The fishing village"), with one line each player says on landing. Tania, whose story is the post, is not on it.
- **Three items.** `toronja` (5 hunger, 2 thirst, roasts into the steak in 20 s), `bistec_toronja` (8 hunger and 5 morale, the morale once a day for each eater) and `camara_bici` (two and a resin make an inner tube at the workbench in 30 s, `camaras_de_bici`).
- **An effect's limit holds on every effect.** `EffectApplier` honours `EffectData.limit` (once a day, once a run, once a reader) for the player the effect lands on, through the run record, as sightings already do; no shipped effect sets one today.
- **Drawn.** The fishermen's house over each roof, the rusted well, the dock (the lighthouse dock's look), the three item icons, hand-drawn to the master palette.
- **The run bot and the bands.** The careful, veteran, novice and four-player lanes are measured with the village pinned against the bunker.
- **Left for later**: the botija, the other balseros' camp and *La cola* at the well, the wedding, *La balsa en la sala*, the bicycle tubes on the flotsam line (wreck and flotsam loot belong to the Duet chat), the grapefruit in the lighthouse's old garden.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: a handmade island's variants drawn whole; one building per roof; the village (its layout, contents, routes and draw); the coast cay's contents and rocky point now describe its standard face.
- `crafting-inventory`: the grapefruit, the grapefruit steak and the bicycle tube with its recipe; an effect's limit on any effect.
- `art-pass`: the fishermen's house, the rusted well, the village dock and the three icons.
- `ui-shell`: the village's name, description and landing line.

## Impact

- New: `resources/islands/variants/coast_cay_caserio.tres` (outside the catalog's folder, reached only through the coast cay's variant); `resources/items/toronja.tres`, `bistec_toronja.tres`, `camara_bici.tres`; `resources/recipes/camaras_de_bici.tres`; art (`casa_pescador.png` and `scenes/art/casa_pescador.tscn`, `pozo_oxidado.png`, three icons, hand sources and recipe rows); tests `test_el_caserio.gd`, `test_el_caserio_solo.gd`, `test_el_caserio_net.gd`.
- Changed: `scripts/data/island_layout_data.gd` (`variants`, `variant_weight`, `variant`), `scripts/data/chain_variant_data.gd` (`layout`), `scripts/levels/generation/chain_variants.gd` (the handmade draw, `variant_of`), `scripts/levels/generation/island_source.gd` (resolve, prepare and the dressing key draw the variant), `scripts/levels/generation/paraje_text.gd` and `paraje_dresser.gd` (the `variant` line, the meta kept), `scenes/levels/sandbar_island.gd` (a building per block), `scripts/art/shelter_art_data.gd`, `scenes/art/terrain_view.gd` and `assets/art/structures/shelter_art.tres`, `decor_art.tres`, `scripts/crafting/effect_applier.gd` (limits), `resources/islands/coast_cay.tres` (the variant), `tests/unit/test_item_sources.gd` (variant layouts count as sources), the tests that need the bunker on a real seed (they pin the standard), `docs/ISLANDS.md`, `docs/ITEMS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
- The standard coast cay is unchanged: on every run seed that draws it, its text and island hash are as before; a test pins this.
- Networking: nothing new is sent. The variant is in the dressed island's text every peer reads (or, undressed, every peer draws it from the same seed); the houses' pick-ups, the well and the routes use the island's existing sync.
- Difficulty: the village has the bunker's water and wood plus the houses' grapefruit, tubes and drums, and its shade is the houses instead of the post; its bands are measured against the bunker.
