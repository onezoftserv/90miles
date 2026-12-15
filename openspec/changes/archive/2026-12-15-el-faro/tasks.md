# Tasks: el-faro

## 1. Standing POIs

- [x] 1.1 `PoiData.stands`; `IslandLayoutData.poi_cells`; `IslandLayoutWriter` emits `poi_cells` for placed standing POIs, writes one `poi <id> <x> <y>` line each (sorted, after the `start` lines, none when empty) and parses them back, refusing an id twice or a malformed line; verify every reef hash test passes unchanged
- [x] 1.2 `IslandLayout.poi_cells` from the layout, each a decor cell under its POI id; a cell off the map is a problem
- [x] 1.3 `IslandGenerator.PAINTERS` maps `LIGHTHOUSE_ISLAND` to `ReefRingPainter`

## 2. The chain and its POIs

- [x] 2.1 `chains/lighthouse_caridad.tres` (family lighthouse, mid, rule `LIGHTHOUSE_ISLAND`, 88×68, 1,250–1,600 land, rock shore with west beach, scrub with a fifth rock, walk bands, raft guaranteed and Gulf Stream, fishing boat, dolphins and the sail rolled, ambient driftwood and dry grass)
- [x] 2.2 POIs `keepers_house` (signature, shade 1, stands, a coil of rope), `lighthouse_tower` (stands, vantage all chain islands, 5 energy), `lighthouse_well` (stands, well cup, unlimited, 20 s), `lighthouse_dock` (stands, shore, 2 driftwood, 2 rope, 2 inner tubes), `old_garden` (stands, 2 mangoes each dawn, 2 sea grapes, an aloe)
- [x] 2.3 `test_el_faro.gd`: six seeds generate with every standing POI's cell in the text and read back, nothing on or behind a POI, the porch shaded, 2–3 routes with the raft and a whole raft's materials for 1 player; the island text round-trips; a reef writes no `poi` line. 200 seeds measured once by hand (design D2)

## 3. The well and the lookout

- [x] 3.1 `Well` (Interactable, 1 s hold, one cup up, the next after `seconds_per_cup`, host state, reliable bucket message and join state, prompt `draw_water` / `wait_bucket` with the seconds left, its own look up and down)
- [x] 3.2 `Lookout` (Interactable, 3 s hold, the POI's harvest effects on the climber, `IslandRoutes.reveal_all` on the host, a reliable `looked_out(peer)` to every peer); `RumboWords` writes the line from the journey for `ALL_CHAIN_ISLANDS` / `NEXT_ISLAND` / the last island
- [x] 3.3 `PoiFittings.furnish` from `SandbarIsland.furnish`: a well or a lookout per standing POI by its data, named by POI id
- [x] 3.4 `hud_text.tres`: prompts `draw_water`, `wait_bucket`, `climb_lookout`; lines `lookout_ahead`, `lookout_next`, `lookout_then`, `lookout_or`, `lookout_sea`

## 4. Art

- [x] 4.1 Hand-draw the tower (32×80), the dock with the oarless rowboat (32×24), the mango tree (32×32), the well (two 24×24 frames: bucket up, bucket down) and the keeper's house (48×48); recipe entries, built sheets, `well_frames.tres`, licence blocks in both `License.txt`; verify `tools/art/check.py` and the art unit tests pass
- [x] 4.2 `decor_art.tres` looks for `lighthouse_tower`, `lighthouse_dock`, `old_garden`; `scenes/art/casa_farero.tscn`; `ShelterArtData` by layout id then chain id, with `lighthouse_caridad` in `shelters` and `hut_shade`

## 5. The fork and the threats

- [x] 5.1 `journey.tres` stops: island 4 holds `reef_traps` and `lighthouse_caridad` (weights 1, 1, offered 2), the rest their main line
- [x] 5.2 `land_crab.tres` gains the lighthouse family; `patrol_boat.tres`'s mid rule loses it
- [x] 5.3 Update the tests that assumed a line (journey tests, the reef tests that travel to island 4 with a seed, the libreta and first-voices runs) to name the heading they sail

## 6. Tests

- [x] 6.1 `test_el_faro_solo.gd`: 1 player, offline, through the shell, on a three-island journey with the lighthouse key second: the fittings stand and the house is drawn over its shaded porch; the well gives one cup, refuses the next until 20 s, then gives it; a full player takes none; the tower costs energy, finds the routes and shows the line naming what is left; land crabs at night and no patrol. The real fork (run seed 1 deals the lighthouse first on island 4) is crossed by `test_la_travesia_run_solo.gd`, the post's turn by `test_los_rumbos_solo.gd`
- [x] 6.2 `test_el_faro_net.gd`: host and client: the client draws a cup through the host and both see the bucket down; a joiner sees the bucket's state; a client's climb shows the line on both
- [x] 6.3 Run bot: `heading` policy (`first`, `main`, a chain id, `random`) and the well as a water source; verify `test_run_bot.gd` passes (re-pin the seed in the GUT context if the fork moves it)
- [x] 6.4 Bands: seeds 1–40 solo and 1–20 four with `--heading=main` (the reef) and `--heading=lighthouse_caridad`; record in design.md, tune if out of band (recorded; no tuning: every gap is inside paired-seed noise)
- [x] 6.5 Import twice, smoke run, the related unit tests and `openspec validate el-faro`
- [x] 6.6 The four-player check's mango (D11): `WorldItem.attach_sync` (count, spawn state and on change), added by the session's pick-up spawn; `test_world_item_count_net.gd` (a client follows a take that leaves some, a joiner sees what is left) and `test_world_item_count_solo.gd`; every `*_net.gd` file passes

## 7. Docs

- [x] 7.1 `docs/ISLANDS.md` §6 (built as) and run structure, `docs/GAME_DESIGN.md` run length, `TASKS.md` (the lighthouse ticked, its follow-ups listed)
