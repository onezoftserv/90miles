## 1. The rule

- [ ] 1.1 `RunKind.carries_on(session)`; `CaptureScene.stays(outcome)` in place of `stays_for_want_of_an_island`, with `carries_on`, `at_sea` and `put_back` set in `IslandTravel.setup`.
- [ ] 1.2 `_finish`: on land as the last island does; at sea the effects, then `put_back` (design D3).
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The words

- [ ] 2.1 The flag `suelta_aqui` (design D5), and the five lines of the spec in both languages, with the conditions on the old five.
- [ ] 2.2 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_soltar_no_es_llevar_solo.gd` (exactly 1 player, offline, through the shell), in a daily: a Médico caught on island 2; rammed leaving island 2, who then builds and launches again; with Caridad's letter; with Marisol; twice on one visit; the letter's two lines. In a normal run and in a clave: the next island, as before.
- [ ] 3.2 `test_soltar_no_es_llevar_net.gd`: a host and a client rammed at sea in a daily stand on the same cells of the island they left, neither held, and launch again; one drowned on a raft of their own and the other caught ashore afterwards, in a daily and on the last island of a normal run: set down with the island as it was.
- [ ] 3.3 The lines: which are said on land, at sea and on the last island of a normal run, one and two players. `test_el_trato.gd` lists the favour's lines and their conditions one by one and changes with them; `test_el_trato_solo.gd`, `test_el_acta.gd`, `test_capture_travel_solo.gd`, `test_el_guardacostas_solo.gd` still pass.
- [ ] 3.4 Import, smoke and GUT pass.

## 4. Documents and checks

- [ ] 4.1 `docs/GAME_DESIGN.md` §9, `docs/v2/daily-seeds-challenges.md` (built), `tasks/soltar-no-es-llevar.md`.
- [ ] 4.2 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
