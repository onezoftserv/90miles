# Design: parajes-del-arrecife

## D1. What was wrong (measured 2026-12-12 on the los-parajes branch, main fc5a384 merged in)

Empty ground, measured as in `los-parajes` D1 (the share of land reached on foot from the first landing cell lying farther than 10 steps of walking from anything standing: palm, tide pool, roof, spawn, raft site, pick-up, sign, decor, creature post), over run seeds 1-20, on the reefs as generated:

| Island | 3 | 4 | 5 | 6 |
| --- | --- | --- | --- | --- |
| Land reached (cells) | 2,000-2,300 | 2,400-2,900 | 3,500-3,800 | 4,200-4,800 |
| Empty ground | 29.8% | 37.5% | 37.5% | 41.3% |

So the late reefs are nearly as bare as the handmade islands were before `los-parajes` (41% and 48%). `brazos-lejanos` laid 3-4 hicaco and 3-7 dry grass on the far halves of islands 5 and 6; they are pick-ups, not places, and nothing stands out there to walk toward. Islands 3 and 4 got nothing.

## D2. Dress the reef after it is generated, in IslandSource, not in the generator

The generator's island (`IslandGenerator.generate`) is pinned by many tests (recorded hashes, 200-seed walk-band and zone loops) and its own checks (walk bands, POI spread, far end) run on it. Dressing is a step after it, in `IslandSource.reef_island`, which is what `generated_island` (the run's cache) and the worker thread (`prepare`) now call: the run's reef is the dressed one, the generator's stays as it was. Seed 0 is never dressed (as for the handmade islands), so a test or dev scene can still ask for a reef as generated through `IslandSource`.

The dressing is `ParajeDresser` as `los-parajes` built it (zones on the emptiest ground, a paraje per zone by weight, each laid from its own SHA-256 stream and put back whole when anything stops being reachable), with three additions:

- `ParajeDresser.generated(island, rules, seed, index, catalog)` wraps a `GeneratedIsland`: a new one whose layout is dressed, whose hash is the dressed layout's `IslandLayoutWriter.digest` (and art key), with the POIs, attempts and report kept and `parajes`, `parajes_notes` and `dressing_ms` added to the report.
- The pool reads `ParajeData.chain_ids` against the layout's chain (`IslandLayoutWriter.CHAIN_META`), beside `layout_ids` for handmade layouts. A paraje names chains in a field of its own because `layout_ids` is checked against the `islands` content folder.
- `keep_cells`: cells kept like markers though no glyph marks them. A reef passes its POIs' anchors and centres (a POI's anchor may be bare ground, and its walk band is timed to its centre).

## D3. Everything the generator stood stays

Every cell whose glyph is not bare ground (the landings, the raft site, palms, every pick-up and every shaded cell) and every POI anchor and centre keep their cell, and the ground within `keep_tiles` (5) of each is never repainted, carved or built on. Every piece laid and every kept cell that was reached on foot from the first landing must still be reached, or the paraje is put back. So the generator's walk bands, routes, far arms, raft site and landings are untouched; the reef's route rows (`route_ids`) and the run's routes are the same. The dressed layout copies every note the base carries (chain, climb) and its id stays `<chain>_<index>`.

Every keeper that rolls from the layout's rows after the island is built (buried caches, heavy loads, route finds, the tide, Ánimo places, nests, posts) now rolls from the dressed rows: the same on every peer, and it keeps clear of the parajes' pieces as it does of everything standing (`RaidDirector._taken`).

## D4. A bigger reef gets more parajes

The handmade islands draw 3 or 4 from `zones`. The reefs grow from 2,000 to 4,800 cells of land across the journey, so a fixed count either leaves island 6 bare or crowds island 3. New `ParajeRulesData.land_per_zone`: when above 0, the count is the land reached on foot over `land_per_zone`, or one more (drawn), clamped to `zones`. The reef's rules: `land_per_zone` 900, `zones` 2-5, `empty_tiles` 10, `apart_tiles` 14 (two more than the handmade islands: the reefs are wider), `keep_tiles` 5, `site_tiles` 6. With `land_per_zone` 0 the draw is the old one, so the handmade islands dress byte for byte as before.

Measured over seeds 1-20 (laid, after the reachability checks): island 3 lays 2-3 parajes, island 4 2-4, island 5 3-5, island 6 4-5. Five kinds can roll on a reef, each once per island, so 5 is the most.

| Island | 3 | 4 | 5 | 6 |
| --- | --- | --- | --- | --- |
| Empty ground, generated | 29.8% | 37.5% | 37.5% | 41.3% |
| Empty ground, dressed | 14.1% | 19.4% | 18.1% | 22.5% |

## D5. Which parajes stand on a reef

- **Kept from `los-parajes`, now also naming `reef_traps`:** the camp of the ones who left (lean-to with its roof, cold embers, drag mark; a rag, dry grass, a rain cup 40%), the dogtooth rock (a rock point into the sea with 2-3 tide pools; oysters, conch, salt) and the thicket (sea grapes, dry grass, wild tobacco 30%, a hutía 70%).
- **New, reef only, new art:**
  - **La luz muerta** (`faro_muerto`): a stubby light tower in faded red and white bands with a broken lantern, on a rock patch 1-3 tiles from the water. Its plate reads «LUZ AUTOMÁTICA. FUERA DE SERVICIO.» (formal, as an official notice is) and under it someone scratched «como to' allá». Gull eggs at its foot (2-3, 70%) and a rope (60%). It is the tallest thing on the reef, 3 tiles, so it reads from far off as somewhere to walk to.
  - **El palo de los nombres** (`palo_de_los_nombres`): a driftwood pole wedged in a cairn, with rags tied to it and the names of the rafts that came through cut into it («Yuniel y Mari, agosto del 94», «Los de Regla, ocho en una balsa», «Papá, llegamos hasta aquí»; «Queda espacio pa' uno más»). Two rags and a rope (50%). The names are invented; 1994 is the year of the balsero crisis.
- **Not on reefs:** the raft for sale (2 inner tubes and 3 driftwood: a reef's 8 driftwood are its raft and its mends and stay exact, `brazos-lejanos`), the stranded boat (the wreck route's launch already lies aground on the reef's shore, and two holed boats would read as the same promise) and the rookery (the coast cay's own; the reefs roll their gull colonies as posts).
- No paraje that names the reef lays driftwood or an inner tube (tested), so the raft and mend counts stay as the generator laid them.

## D6. The dressed reef's text

`IslandLayoutWriter.write` stays the canonical text of every generated island. A dressed one adds, after the `id` line, what the generator never writes: `tidepool <glyph>`, one `decor <glyph> <look>`, `sign <glyph> <look> <es> <en>` (the words percent-encoded as `ParajeText` writes them) and `creature <glyph> <id>` each, sorted by glyph, and `shelter <glyphs>` (the shade the shelter art stands on, `IslandLayout.SHELTER_META`). An island as generated has none of them, so its text, and every recorded hash, is unchanged. `parse` reads them back and refuses a glyph that is not one character of the alphabet, a decor or creature glyph given twice, a creature the catalog does not have, and a second `tidepool` or `shelter` line; the alphabet now includes the glyphs a dressing may add (`ParajeDresser.ALPHABET`), and a terrain line may name dune, which a paraje may paint. `ParajeText.word`, `unword` and `sorted_chars` became public for this.

## D7. Co-op

Nothing new on the wire. A reef's hash travels in `travel_to` and the world state as before; it is now the dressed reef's, and every peer dresses its own reef from the same seed with the same data, so they agree. `IslandSource.prepare` dresses on the worker thread that generates the next reef (the thread's catalog copy loads every paraje first). A client whose reef differs (another version) asks the host once and builds the host's from the text, dressing included (`test_island_generator_net`'s mismatched client now does exactly that). The text of a dressed island 6 is about 17 KB, under `MAX_ISLAND_TEXT` (64 KiB).

## D8. Difficulty

Targets from the rebalance pass: careful nothing carried 35-55%, veteran at most 65%, novice nothing at most 15%. Measured with the run bot on the same code (main after #185 and #189) with the reefs dressed and as generated (`--set=res://resources/chains/reef_traps.tres:parajes/zones=Vector2i(0,0)` lays no paraje), seeds 1-20, wins of 20:

| | dressed | as generated |
| --- | --- | --- |
| Careful solo (attentive, sight 11) | 15 | 14 |
| Careful four | 9 | 8 |
| Novice solo | 0 | 1 |
| Veteran solo (`--meta=0`) | 15 | 16 |

The dressing moves nothing beyond a win either way (the noise of 20 seeds is about 2). Careful and veteran solo sit above their targets on both columns: that is main after #185 (the tiger's launch toll), whose re-tune belongs to `agua-dulce` (#195), so this change does not tune around it. Careful solo stays a median 41-103 s on islands 3-5 (it lands beside a route and leaves), so few of its runs walk to a paraje at all; the parajes are there for players who explore, which the bot does not.

## D9. Reference games

- **Don't Starve Together** (wiki pages "World Generation", "Set Pieces"). Borrowed: set pieces are dropped into a generated world after its land and biomes are laid, never instead of them, and they are what gives a far corner a reason to walk there (the failed survivor's camp again, and the landmark you see from afar). Rejected: set pieces that are traps or bosses; a paraje is a place and some salvage.
- **Brogue CE** (`src/brogue/Architect.c`: `digDungeon`, `addMachines`, `runAutogenerators`). Borrowed: the level is built and checked first, then machines and autogenerators dress it, each refused when it would block passable ground. That is this change's order: the generator builds and checks the reef, then the dresser lays parajes that keep every kept cell reached. Rejected: autogenerators keyed to depth tables; a reef's count follows its land instead (`land_per_zone`).
- **Shattered Pixel Dungeon** (`levels/RegularLevel.java`: `initRooms`, `standardRooms`, `specialRooms`). Borrowed: a bigger level gets more rooms (SPD scales its standard room count with the level), as a bigger reef gets more parajes. Rejected: picking the rooms before the layout; our reef's shape comes first.
- **DCSS** (`dungeon.cc`: `_place_minivaults`, `_build_secondary_vault`). Borrowed: minivaults placed on a level already built, each checked for connectivity and given up quietly when it does not fit; the level's own features are never moved for them. Rejected: DCSS's vault language; a paraje is a data file.

Ideas and structure only; no code, data or text from any of them.

## D10. What is left

- The parajes stand on islands 1-6 now; more kinds would vary *which* places appear (each is a data file, and a reef-only one needs only `chain_ids`).
- The ghost net (`la-red-fantasma`, open as PR #193) stands a route's starter POI on the reef at a cell no glyph marks (`IslandLayoutData.route_starts`, kept off `GeneratedIsland.pois`). When both changes are on main, the dresser must keep those cells like POI anchors; whichever lands second adds it.
