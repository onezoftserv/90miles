# Tasks

## 1. The favour in `la_captura` (data)

- [x] 1.1 `beat_la_captura.tres`: the favour's plea entry (priority 3, no next state): conditions ANY_PLAYER carries `carta_de_caridad` (first), `captura_trato` unset, and a negated ANY_PLAYER copy of the release's check; lines (the envelope, the textbook, the carrier's answer singular/plural, his answer singular/plural, the off-to-port line, the formal acta line); effects `captura_previa`, `captura_trato`, TRAVEL_NEXT_ISLAND (D1-D6, D10)
- [x] 1.2 The spent entry (plea, priority 3, on to the outcome): the letter carried, `captura_trato` set, the same negated check; his line singular/plural (D7)

## 2. A release with no island ahead (D8)

- [x] 2.1 `CaptureScene`: `has_next_island` seam (unset reads true), `goes_on(outcome)`, and `_finish` staying when an onward outcome has no island ahead: set down on the landing cells before the scene ends, every effect but TRAVEL_NEXT_ISLAND, the visit's acta flag set
- [x] 2.2 `IslandTravel`: set the seam beside `in_final_crossing`

## 3. The endings (D9)

- [x] 3.1 `ending_todos`, `ending_los_que_llegamos`, `ending_solo`, `ending_el_nino`: the star line gated on `captura_trato`, after the other epilogue lines, before the credits (Todos: before `inning`)
- [x] 3.2 `ending_devuelto`: its own line, after the sunk-car line, before the credits

## 4. Tests

- [x] 4.1 `test_el_trato.gd`: the entries, priorities, condition order, the negated check matching the release's, effects, lines in both languages and both numbers, the formal acta, panel fit, the five ending lines and their order, pages with and without the flag
- [x] 4.2 `test_el_trato_solo.gd` (1 player, offline, real shell): the favour on island 2 and the landing on island 3 with letter and lighter; the second capture's spent line and return; the Médico first; Marisol first; the release on the last island of a short journey (plea and letter); the card after the favour
- [x] 4.3 `test_el_trato_net.gd`: host and client, the client's player carries the letter: same lines on both peers, the client speaks, the flag reaches the client
- [x] 4.4 Re-pins: `test_capture_data.gd` (five plea entries, the favour closes the scene), `test_los_finales.gd` (four epilogue lines), `test_capture_scene.gd` and `test_capture_travel_solo.gd` ("Released from the last island")

## 5. Docs

- [x] 5.1 docs/CHARACTERS.md: Rodríguez's *El trato del capitán* as built
- [x] 5.2 TASKS.md: tick Rodríguez's line and add the el-trato entry

## 6. Checks

- [x] 6.1 Import twice clean; smoke; the four headless launches with no ERROR lines (here and in #242's CI, 2026-12-14)
- [x] 6.2 The capture, ending, Marisol, el-acta and la-farera test files, and `test_run_bot` (75 related files, 605 tests, after main's #233 merged in; the full suite green in #242's CI)
