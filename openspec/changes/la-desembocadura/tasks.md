# Tasks

## 1. The river and its edges

- [x] 1.1 The maze painter's shared steps made callable (design D2): land, spit, lee shore, patch field, hammock, pond seeds, ponds, counts; the maze paints exactly as before.
- [x] 1.2 `RiverMouthPainter` (D2): the mouth on the far half of the mangrove coast, the walk with its drifting width, the 3-cell keep from the sea after the mouth, the head's checks, ponds from what is left, brackish river cells; its row in `IslandGenerator.PAINTERS` under `RIVER_MOUTH`.
- [x] 1.3 Brackish water's glyph `(` in `IslandLayoutWriter.EXTRA_TERRAIN_GLYPHS` (D3), written only when the island has it.
- [x] 1.4 `PoiPlacer`: `LAGOON_EDGE` (land beside brackish water) and brackish inner water for `CHANNEL` (D4).
- [x] 1.5 `IslandRoutes.shore_water_cell` takes its water kinds; a starter's carrier may float on brackish water (D5).

## 2. The bull shark

- [x] 2.1 `CreatureNav` water grids open brackish cells (D6).
- [x] 2.2 `CreaturePosts._free` offers never-walked water cells round a POI for a rule that lists them (D7).
- [x] 2.3 `CreatureWorld.company_near` (D10).
- [x] 2.4 `PatrolCircleStrike`: ALONE through `qualifies(body, data, world)`, the NOISE → FLEE counter, the home range from `prowl_tiles` (D9).
- [x] 2.5 `creatures/tiburon_toro.tres` (D8): numbers, counters, album, codex and hint lines; its sheet recoloured from the reef shark (D11) with its License and credits lines; its libreta note (last row of `apuntes.tres`).
- [x] 2.6 The bull shark's posts row, last in `creature_posts.tres` (D7).

## 3. The river mouth

- [x] 3.1 `pois/lancha_de_pasaje.tres` (`LAGOON_EDGE`, its loot) and its hand-drawn decor look (D11).
- [x] 3.2 `mangrove_maze.tres` lists the variant `rio` (D1): names, description, landing line, signature and walk band, overrides.

## 4. Tests

- [x] 4.1 `test_la_desembocadura.gd`: the draw over 400 seeds; the river painter over 200 seeds (no fallback, one river from the sea to within 6 of the hammock, none within 2 of it, land count, no mangrove beside deep water, the spit west); every place reached over land and shallows; the skiff by the river with its carrier on it; the maze's text and hash over 40 seeds; the launch and its loot; the bull sharks' posts in the river by the launch, none on a maze; the creature grid paths up the river; ALONE with no company, a companion and a second player; the noise sends it off for 20 s and the reef shark ignores it; the home range over 120 s; the reef shark unchanged; a client builds the same river mouth from its text.
- [x] 4.2 `test_la_desembocadura_solo.gd` (1 player, offline, through the shell on a real river seed): land, the line and the map name, the launch's loot, two bull sharks in the river; swimming alone in the river is struck for 30; climbing onto the bank before the circle ends is not; the conch horn sends it off; the album and the note.
- [x] 4.3 `test_la_desembocadura_net.gd` (host and client): the same river mouth (hash, river, launch); the client sees the bull shark circle and strike the host; two players swimming together are never struck.

## 5. Run bot, bands, docs

- [x] 5.1 Run bot (D12): the circle escape to land, the `RUNBOT bull` line; probe on pinned river seeds 1–3.
- [x] 5.2 Bands (D13) in a frozen copy; tune the river mouth only if out of band.
- [x] 5.3 Docs: `docs/ISLANDS.md` (mangrove, Chain variants "Built as"), `docs/BESTIARY.md` (row 16 as built), `TASKS.md`, `docs/CONTENT_MANIFEST.md`; design.md "Bands".
- [ ] 5.4 Final checks: import twice, smoke, art checks, the affected GUT batch, `openspec validate la-desembocadura`.
