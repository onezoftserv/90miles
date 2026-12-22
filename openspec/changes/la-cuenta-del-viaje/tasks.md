## 1. The mark

- [ ] 1.1 `RunMark` (node of `IslandTravel`): `mile`, `minute`, `most`, `began`; `watch(crossing)`; the hour of a landing; the rule of `GameShell._furthest_mile`, which now asks it; `sea_mile` goes; `mile` in `CoopSession.WORLD_STATE_TYPES` and in the travel's join state, from which a guest's mark starts.
- [ ] 1.2 `about` in the kept file, written at every save and read back on going on, alone and in a group.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The count

- [ ] 2.1 `RunScore`: the twelve fields, `number()`, `mile()`, `day()`, `to_details()`, `from_row(number, details)`, `row_text(locale)`, `of_run(session, summary, mark)`; typed, with no node.
- [ ] 2.2 The oficios' numbers and the test that wants one for each file.
- [ ] 2.3 `CoopSession.receive_score`, `score`, `score_received`; the host sends it from `_check_run_over`, with the run's name and date, and again to whoever joins or comes back while it has that run (design D6).
- [ ] 2.4 The row's texts and their English.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_la_cuenta_del_viaje.gd`: the spec's table of numbers; there and back through the twelve; 10,000 made-up trips sorted by the number and by the three rules in words come out in the same order; the ends of every range.
- [ ] 3.2 `test_la_cuenta_del_viaje_solo.gd` (exactly 1 player, offline, through the shell): the minute of a mile gained at sea; a sleep moves it and a pause does not; cut at mile 27, going on and dying on the island: the summary and the count say 27 with the first hour; stayed with the family; sent back; landed with two.
- [ ] 3.3 `test_la_cuenta_del_viaje_net.gd`: three players, one dropped while standing, one dead, one who joined on island 3; the same number on every peer, each with their oficio; one dropped before the end and back at the host's summary, within the 90 seconds and after them, has it too; a message from a guest, with eleven numbers or out of range changes nothing.
- [ ] 3.4 `test_la_pausa_larga.gd` and `test_run_summary.gd` still pass.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Documents and checks

- [ ] 4.1 `docs/v2/daily-seeds-challenges.md` (built), `docs/v2/steam.md` (the twelve, if it lists them), `tasks/la-cuenta-del-viaje.md`.
- [ ] 4.2 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
