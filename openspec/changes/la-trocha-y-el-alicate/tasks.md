# Tasks

## 1. The trail (CUT_PATH)

- [x] 1.1 `TrochaTuning` and `trocha_tuning.tres` (D1, D2): the capability, the ground, 0.8, ten cells a use, the colours; verify: unit cases (the shipped values, its checks)
- [x] 1.2 `TrochaKeeper` (D1, D2, D3), furnished by `SandbarIsland` where the ground has mangrove: the host's cut, the wear, the batch to clients, the whole trail to a joiner, `speed_factor`, the drawing; `PlayerBody` reads it; verify: unit cases (bare hands cut nothing, the machete cuts where it stands, a cut cell is quick for anyone, a use every ten new cells, the dead and the gone cut nothing, no mangrove no keeper)

## 2. The freighter's nails (PRY_NAILS)

- [x] 2.1 `PryData`, `PoiData.pry`, its content check; `casco_carguero.tres` (nails, 2, 4, `nail_plate`); `test_data_classes` re-pinned to 47; verify: unit cases (the data, the check's four errors)
- [x] 2.2 `PrySpot` (D4, D5) stood by `PoiFittings`; the tool verb row (pliers on `nail_plate`, 4 s, wear 1); prompts and labels in `hud_text.tres`; the item card phrase; verify: unit cases (bare hands, the pliers' four pulls and wear, the stripped prompt)

## 3. Quicker repairs (REPAIR)

- [x] 3.1 The tool verb row (pliers on `repair`, 0.5, wear 0) and `ToolVerbs.repair_share` (D6), read by `RouteSighting`, `Well` and `Generator`; `test_tool_verbs` re-pinned for a repair row that never wears; verify: unit cases (the share, the well's and the generator's fix halved)

## 4. Solo and co-op

- [x] 4.1 `test_la_trocha_y_el_alicate_solo.gd` (1 player, offline): through the shell on the mangrove key, half speed bare-handed, 0.8 with the machete, the trail left behind and quick with nothing in hand; through the shell on the shipwreck reef, the plates by the hull, bare hands read what it takes, a 4 s hold with pliers gives two nails; on the sandbar, the wreck bailed in 5 s with pliers; verify: passes
- [x] 4.2 `test_la_trocha_y_el_alicate_net.gd`: the host's trail on a client's copy, its prediction, a joiner's whole trail; a client's pull reaches the host, the client hears what is left and gets the nails, a joiner finds what is left; verify: passes

## 5. Docs and checks

- [x] 5.1 Docs: `docs/ITEMS.md` (what runs today), `docs/ISLANDS.md` §3 and §8, `TASKS.md`
- [x] 5.2 Import twice clean, smoke 0 problems, `openspec validate la-trocha-y-el-alicate`, the full suite
