# Tasks: las-noventa-millas

## 1. The bar

- [x] 1.1 `FinalBarPainter` (D2); `IslandGenerator.PAINTERS` maps `TIDAL_SANDBAR` to it
- [x] 1.2 `PoiPlacer` placement `OFFSHORE` and `PoiData.offshore_tiles`
- [x] 1.3 `PoiData` sign fields; `IslandLayoutWriter.emit` gives a signed POI's anchor a glyph and an `IslandSignData`; every reef, lighthouse, mangrove and rock hash test passes unchanged
- [x] 1.4 `chains/final_sandbar.tres` (D3), POIs `resaca_del_banco` and `el_pilote`, numbers set by generating 200 seeds (recorded in D3)

## 2. The last tide

- [x] 2.1 `TideTuning.flood_at`, flood lines and hints; `TideKeeper` flood mode: rings, host clock, steps on the live ground, `receive_bar_step` and the join state, fires out, the creatures' grids, a `bar_flooded` signal (the `bar_` names sit beside the king tide's)
- [x] 2.2 `IslandRoutes.force_out` (D7); `SandbarIsland` calls it at the last step on the host
- [x] 2.3 `ChainData.raftless_kit` and the landing with no raft (D8)

## 3. Telling it

- [x] 3.1 `TideMark` on a flooding island; `FloodWatch` (lines, hints); `NorteWatch` quiet on a flooding island; the weather window's hint
- [x] 3.2 `KeyWestGlow` (D10)

## 4. Art

- [x] 4.1 Hand-draw the piling (16×32); recipe entry, built sheet, licence blocks in both `License.txt`; `structure_art.tres` sign look `pilote`; `tools/art/check.py` and the art unit tests pass

## 5. The journey

- [x] 5.1 `journey.tres` island 6 `final_sandbar`, stop 6, mile 70; island 5 at mile 52 (the last leg stays the longest)
- [x] 5.2 Update the tests that read island 6 or pin a run through it
- [x] 5.3 Fefa, Tito and Alfredo stand on island 5, the last reef (D13); their tests and the traders spec follow

## 6. Tests

- [x] 6.1 `test_las_noventa_millas.gd`: generation over seeds, terrain, contents, the piling offshore with its sign, the rings and steps (pure), the text round trip, the deal, the raftless kit
- [x] 6.2 `test_las_noventa_millas_solo.gd`: 1 player, offline, through the shell: land on the bar; the steps flood the rings at their times; a paused tree holds the tide; a fire goes out; the lines, the hint and the tide mark; read the piling's board; the raft leaves with the player at the last step on a loose raft; no raft means nobody leaves; a raftless landing builds a raft from the bar's driftwood; the glow at night; the shipped journey's island 6
- [x] 6.3 `test_las_noventa_millas_net.gd`: host and client: the same bar; the client's ground floods with the host's steps; both leave with the tide; a joiner reads the flood
- [x] 6.4 Run bot on the final bar; `test_run_bot.gd` passes (re-pin if island 6 moves its seed)
- [x] 6.5 Bands (D12): seeds 1–40 solo and 1–20 four, G against M; record in this design, tune if out of band
- [x] 6.6 Import twice, smoke run, the related unit tests and `openspec validate las-noventa-millas`

## 7. Docs

- [x] 7.1 `docs/ISLANDS.md` §9 "Built as", `docs/GAME_DESIGN.md` run length, `TASKS.md`
