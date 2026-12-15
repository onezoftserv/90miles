# Tasks: la-balsa-en-la-sala

## 1. Data

- [x] 1.1 `ChoiceData.needs`, `refusal_es/en`, `outcome_es/en`; `SetPieceData.party_radius_tiles`; `IslandLayoutData.set_piece_cells`; `EffectData.Kind.LAY_VESSEL` appended (its `ref_id` read as a recipe); the content check's new reports (D1, content-data); verify: the data test loads them, the validator reports a bad cell, a bad vessel and a choice with no words
- [x] 1.2 `set_pieces/balsa_en_la_sala.tres` (chance 0.6, from island 2, three choices, the window's needs, the lines) and the village's cell (61, 30); verify: the catalog loads it with no errors

## 2. The site

- [x] 2.1 `SetPieceSites` (the roll, pins, the run flag's name) and `SandbarIsland` placing each rolled piece's site over its house (D2, D3, D4); verify: the same site on two peers, none at seed 0, 200 to 280 of seeds 1-400, a taken piece stands closed on a revisit, each seed draws the same coast cay after the roll
- [x] 2.2 `SetPieceSite`: its interactable (priority 0, prompt), the host's checks and the outcome (D6, D7), the state to every peer and to a joiner (after its join state, `CoopSession.join_state_sent`), the run flag; verify: unit tests of each check and each choice on the host
- [x] 2.3 `LAY_VESSEL` (D8): `BuildSite.finish_whole`, `Raft.fit_whole`, the parts when a raft is there; verify: a raftless arrival gets 115 of 115 and its deposits back, a beached raft is untouched and the parts lie at the site
- [x] 2.4 `ALERT_PATROL` (D9): `InformerKeeper.hurry(session)` shared with the informer; verify: an empty cay gets its rule's boats, the informer's tests still pass

## 3. The panel and the look

- [x] 3.1 `SetPiecePanel` on the HUD, opened by `InteractPrompt`'s set-piece press (D5); verify: solo through the shell: three rows, the window dimmed alone, its refusal line, pause and walking away close it
- [x] 3.2 The lines (D10): the outcome, the raft laid or stripped, the report, on every peer for a live choice only
- [x] 3.3 `SetPieceLook` and the two house drawings (D11); verify: the art check and the art unit tests pass, the house shows each state

## 4. Tests and docs

- [x] 4.1 `test_la_balsa_en_la_sala.gd` (data, roll, placement, each choice, the vessel, the report), `_solo.gd` (1 player, offline, through the shell), `_net.gd` (host and clients: a client's pick, two asks, out of reach, a joiner); verify: all pass
- [x] 4.2 The run bot (D12): seeds that draw the village with the piece play as before; verify: paired runs equal
- [x] 4.3 Docs: `docs/ISLANDS.md` (set piece 16 built as), `docs/LORE.md` (status table), `TASKS.md`; verify: each names what was built and what waits
- [x] 4.4 Final checks: import twice clean, smoke 0 problems, the art and audio tool tests, `openspec validate la-balsa-en-la-sala`, the full suite in CI's three shards
