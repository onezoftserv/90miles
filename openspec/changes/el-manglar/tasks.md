# Tasks: el-manglar

## 1. Mangrove ground

- [x] 1.1 `MovementModel`: land speed ×0.5 on mangrove (every posture), energy per second unchanged; hammock full speed; unit tests for walk, run, crouch and crawl in the roots
- [x] 1.2 `GridTerrain.is_shaded` true on mangrove, `is_roofed` unchanged; heat falls in the roots at midday; rain still soaks
- [x] 1.3 `SitePlacer`: no site on mangrove for a recipe without its own terrain list (`ground_fits` and `free_cell`); the small fire, the still and the rain catcher list the hammock, as the shovel pit does
- [x] 1.4 `IslandLayout.WALKABLE` and `PoiPlacer.LAND_TERRAIN` gain mangrove and hammock; `NpcPlacement` dry ground gains the hammock; check every reader (anima, places, the landing scatter) keeps people and pick-ups off water
- [x] 1.5 Island text glyphs for mangrove and hammock, written only when used; every reef hash test passes unchanged
- [x] 1.6 `IslandGrid.walk_costs` and a weighted `chamfer_walk` (cost mask); the generator, validator and playground use it; reef walks unchanged

## 2. The painter

- [x] 2.1 `ReefRingPainter.land_of` (the land steps, public), the reef's `paint` calling it with the same draws; reef hashes unchanged
- [x] 2.2 `MangroveMazePainter`: water budget, spit, bands, patch field, channels, ponds, hammock; `IslandGenerator.PAINTERS` maps `MANGROVE_MAZE` to it
- [x] 2.3 `PoiPlacer` placements `CHANNEL` and `MANGROVE_EDGE`

## 3. The chain, POIs and the skiff

- [x] 3.1 `chains/mangrove_maze.tres` (D4), its walk bands, routes (raft and skiff always; dolphins, fishing boat, board rolled) and ambient driftwood
- [x] 3.2 POIs `lancha_turistica`, `hamaca_dura`, `cangrejal`, `ostionera`, `esquife_varado` (D5, D6); the reef's `palm_grove` and `caseta_alquiler` placed on the mangrove
- [x] 3.3 `routes/esquife.tres` (D7) and its prompts in `hud_text.tres`; route content checks
- [x] 3.4 `land_crab.tres` gains the mangrove family

## 4. Art

- [x] 4.1 Hand-draw the sunk tour boat (48×32), the hammock's trees (48×32), the crab mounds (32×16) and the skiff on its side (32×16); recipe entries, built sheets, licence blocks in both `License.txt`; `tools/art/check.py` and the art unit tests pass
- [x] 4.2 `decor_art.tres` looks for the standing POIs; the skiff's carrier look

## 5. The fork

- [x] 5.1 `journey.tres` stop 3: `reef_traps` and `mangrove_maze` (weights 1, 1, offered 2); act 2 named "Los cayos" / "The keys"
- [x] 5.2 Update the tests that read island 3 as a reef with a run seed, and any that read act 2's name

## 6. Tests

- [x] 6.1 `test_el_manglar.gd`: 200 seeds generate within the attempts (by hand, recorded in this design) and six seeds in the suite: the biome rule, channels, ponds, the hammock, the spit, reachability, walk bands at mangrove speed, the raft's and the skiff's parts, the text round trip
- [x] 6.2 `test_el_manglar_solo.gd`: 1 player, offline, through the shell: turn the post on the coast cay, land on island 3 `mangrove_maze` (the row names "Los cayos"); walk the roots at half speed, hidden; heat falls in the roots at noon and the rain still soaks; no fire on mangrove, but on the hammock and the sand; bail and mend the skiff and leave in it
- [x] 6.3 `test_el_manglar_net.gd`: host and client: the client's walk through the roots matches the host's; the client mends the skiff through the host and both see each step; a joiner sees the skiff's care
- [x] 6.4 Run bot: headings joined by `+` (`--heading=mangrove_maze+main`), the roots weighed 2 in its land walk; `test_run_bot.gd` passes (re-pin in the GUT context if the fork moves its seed)
- [x] 6.5 Bands: seeds 1–40 solo and 1–20 four with `--heading=main` and `--heading=mangrove_maze`; record in this design, tune if out of band
- [x] 6.6 Import twice, smoke run, the related unit tests and `openspec validate el-manglar`

## 7. Docs

- [x] 7.1 `docs/ISLANDS.md` §3 (built as) and run structure, `docs/GAME_DESIGN.md` run length, `TASKS.md` (the mangrove ticked, follow-ups listed); tell the croc-boss thread where the skiff lies
