# Tasks: los-finales

## 1. Data

- [x] 1.1 `NpcData.arrival_ending` (int, -1 none, `@export_enum` over the five endings), documented as the companion's ending when it arrives.
- [x] 1.2 `dialogue/ending_el_nino.tres` (kind ENDING, ending 4): title, `wave`, `vessel` with one state per vessel and `vessel_any`, Yunior's arrival lines, `loss` (state `loss`), the phone call, the epilogue lines, his credits last. Spanish with the English beside it.
- [x] 1.3 Epilogue lines in `ending_todos.tres`, `ending_los_que_llegamos.tres`, `ending_solo.tres` (piling with no condition, galleguito on `galleguito_a_bordo`, almendrón on `almendron_a_bordo`) and `ending_devuelto.tres` (galleguito's Devuelto line, almendrón on `almendron_a_bordo` and not `almendron_hundido`, sunk car on `almendron_hundido`), placed as design D4 says.
- [x] 1.4 A `credits` slot in every scene that lacked one (*Solo*, *Los que llegamos*, *Devuelto*, *El Niño*), after the epilogue and before the page a companion owns at the end; *Todos*' epilogue moves before Yusnavy's `inning`.

## 2. Code

- [x] 2.1 `EndingScene`: the El Niño id; `pick(..., arrival)`; `arrival_of(fates, catalog)`; `holds(conditions, flags)`; line conditions in `pages` (scene lines and pulled-in state lines); role conditions and NPCs that never joined in `slot_lines`; `fill` passes the summary's flags and the arrival.
- [x] 2.2 `RunSummary.flags`, copied from the session's run record in `collect`.
- [x] 2.3 `RunRecord.flag_changed`, emitted only on a change; the class comment says the host's flags are mirrored to clients.
- [x] 2.4 `CoopSession`: on the host, each flag change goes to every client (`receive_run_flag`); a joiner or a rejoined player gets the set after its kills (`receive_run_flags`); bounds and the host check on both.

## 3. Tests

- [x] 3.1 `test_los_finales.gd`: the pick order with an arrival ending (devuelto first, before solo, a dead kid picks nothing), `holds` for every supported kind and negate, a line's conditions, epilogue placement in all five scenes (El Chino's last page, Tania's last wall, Devuelto's last line), a never-met NPC's gated role, a met companion's gated role, both languages on every new line.
- [x] 3.2 `test_los_finales_solo.gd` (exactly 1 player, offline, through the shell): a landing with `almendron_a_bordo` set shows the line, one without does not; a fixture companion naming El Niño lands with the player and the card opens on "El Niño."; nothing is sent.
- [x] 3.3 `test_los_finales_net.gd`: a flag set and cleared on the host reaches a client; a joiner gets the set; a client's own message changes nothing; host and client fill the same ending pages.
- [x] 3.4 Re-pin with dated comments any test that reads a card by page index or counts pages (`test_la_cuenta.gd`, the companion tests).

## 4. Checks

- [x] 4.1 `openspec validate los-finales`; import twice with no ERROR; smoke run (10 frames, 0 problems).
- [x] 4.2 The test files that touch endings, the summary, companions, run flags and the session, one at a time; then the full suite in CI (green on #223, merged 2026-12-13).
- [x] 4.3 Tell the companions thread `arrival_ending` is on main; el-estrecho 5.1 points here (their `yunior`, #241, names El Niño as his arrival ending).

## Workflow follow-up

- Archive after the quest changes that fill the slots (Ramón, Caridad, Rodríguez) are on main.
