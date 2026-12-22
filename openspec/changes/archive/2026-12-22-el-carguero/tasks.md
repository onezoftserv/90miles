# Tasks: el-carguero

## 1. The chain and its hull

- [x] 1.1 `IslandGenerator.PAINTERS` maps `FREIGHTER` to `ReefRingPainter`
- [x] 1.2 `chains/wreck_freighter.tres` (family shipwreck, far, rule `FREIGHTER`, boss El Tigre, 96×72, 1,300–1,700 land, rock shore with a west beach, rock and scrub inside, walk bands, the raft guaranteed and the wreck repair, fishing boat, dolphins and sail rolled, ambient driftwood and dry grass)
- [x] 1.3 POI `casco_carguero` (signature, stands, 3 rows behind, shade 1, on rock 5 tiles from the water; the galley's nails, cans and caldero, the camp's cloth and rope, the captain's binoculars within 4 tiles)

## 2. Art

- [x] 2.1 Hand-draw the hull (48×48: rust, rivets, portholes, the graffiti painted over and again, a tarp over the camp hole); recipe entry, built sheet, licence blocks in both `License.txt`; verify `tools/art/check.py` and the art unit tests pass
- [x] 2.2 `scenes/art/casco_carguero.tscn`; `shelter_art.tres` gains `wreck_freighter` in `shelters` and `hut_shade`

## 3. The fork, the threats and the errands

- [x] 3.1 `journey.tres` stop 5 holds `reef_traps` and `wreck_freighter` (weights 1, 1, offered 2)
- [x] 3.2 `land_crab.tres` gains the shipwreck family; the reef rules of `morena.tres`, `reef_shark.tres` and `el_tigre.tres` gain it; no patrol rule names it
- [x] 3.3 `found_pages.tres`: the watch beside `casco_carguero` (from island 4, once a run, while `companion_yunior_alive`)
- [x] 3.4 Update the tests that assumed island 5 is a line (fixed stops, the fork table, seeded runs through island 5) to name the heading they sail

## 4. Tests

- [x] 4.1 `test_el_carguero.gd`: six seeds generate with the hull's cell in the text and read back, nothing on or behind it, its camp the only shade, the galley by it, 2–3 routes with the raft and a whole raft for 1 player; the text round-trips; island 5 deals both ways; the creatures; Yunior's errands
- [x] 4.2 `test_el_carguero_solo.gd`: 1 player, offline, through the shell on a three-island journey with the wreck second: the hull drawn over its shaded camp, the galley and the binoculars picked up alone, land crabs at night and no patrol
- [x] 4.3 Import twice, smoke run, the related unit tests and the full suite; `openspec validate el-carguero` (ticked at the archive, 2026-12-22: the change is on main, merged through its pull request's CI)
- [x] 4.4 Run bot: seeds 1–40 solo and 1–20 four with `--heading=main`, `wreck_freighter+main` and `wreck_freighter`; record in design.md (seeds 1–20: the wreck is easier than the reef on island 5; left to the difficulty task)

## 5. Docs

- [x] 5.1 `docs/ISLANDS.md` §8 (built as), `TASKS.md` (the shipwreck reef ticked, its follow-ups listed)
