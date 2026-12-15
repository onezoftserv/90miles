# Tasks: el-caserio

## 1. A handmade island's variants

- [x] 1.1 `IslandLayoutData`: `variants` (ChainVariantData), `variant_weight` (1.0), `variant(id)`; reference fields. `ChainVariantData.layout` (a hand-drawn layout drawn whole in the island's place; chains ignore it).
- [x] 1.2 `ChainVariants`: the raffle over an owner id, a list and a standard weight (`pick` for chains unchanged); `pick_layout`, `drawn_layout` (one kept copy per island and variant, the island's id, the `variant_id` meta); `variant_of` finds a handmade island's variant.
- [x] 1.3 `IslandSource`: `resolve`, `prepare` and `is_preparing` draw the variant of a handmade island and dress the drawn copy; seed 0 the standard unless pinned.
- [x] 1.4 `ParajeDresser` keeps the variant meta on what it makes; `ParajeText` writes `variant <id>` after `base` (only for a variant) and builds a client's island from the variant's layout.
- [x] 1.5 Unit tests: the draw (weights over 400 seeds, seed 0, pins), a standard coast cay's text and hash unchanged on seeds 1-40 (against a copy with no variants), a village's text round trip, the readers.

## 2. One building per roof

- [x] 2.1 `SandbarIsland._place_shelter`: one building per block of `shelter_block` (side or corner joined), `Shelter`, `Shelter2`...; `ShelterArtData` hut shade per variant key; `terrain_view` reads it.
- [x] 2.2 Tests: three houses on the village, one post on the bunker.

## 3. The items

- [x] 3.1 `toronja`, `bistec_toronja`, `camara_bici` (ITEMS.md numbers), recipe `camaras_de_bici` (workbench, 2 + 1 resin → 1 inner tube, 30 s, known to all).
- [x] 3.2 `EffectApplier` honours `EffectData.limit` through the session's `RunRecord` (host), keyed by effect and player.
- [x] 3.3 Tests: eating, roasting, the steak's morale once a day, the recipe, the limit.

## 4. The village

- [x] 4.1 Draw `resources/islands/variants/coast_cay_caserio.tres` from the coast cay's rows: the post gone, three houses, the well, the dock, the parts and the almendrón's start, glyphs, signs (three slogans with replies), names, description, routes (raft, Ramón 0.4, the almendrón 0.6).
- [x] 4.2 `coast_cay.tres` lists the variant `caserio` (0.5, landing line, Tania absent, its layout).
- [x] 4.3 Art: `casa_pescador` (sheet, scene, shelter entry, hut shade), `pozo_oxidado` and `muelle` decor looks, three icons; hand sources, recipe rows, licence blocks.
- [x] 4.4 `test_item_sources` counts a handmade island's variant layouts; the tests that need the bunker on a real seed pin the standard.
- [x] 4.5 Tests `test_el_caserio.gd` (layout counts, the coast matches the standard's, the draw, routes over 200 seeds), `test_el_caserio_solo.gd` (1 player, offline, through the shell: landing, the line, the houses, the well, the grapefruit at dawn, the almendrón), `test_el_caserio_net.gd` (host and client: the same village, a client's drink at the well and take in a house).

## 5. Run bot, bands, docs

- [x] 5.1 Run bot on the village (seeds 1-3): no stuck agent, wins as the bunker does; a rule only if needed.
- [x] 5.2 Bands (design D18) in a frozen copy; tune the village's numbers only if out of band.
- [x] 5.3 Docs: `docs/ISLANDS.md` (coast cay, Chain variants "Built as"), `docs/ITEMS.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`; design.md "Bands".
- [x] 5.4 Final checks: import twice, smoke, the affected GUT batch, art checks and unit tests, `openspec validate el-caserio`.
