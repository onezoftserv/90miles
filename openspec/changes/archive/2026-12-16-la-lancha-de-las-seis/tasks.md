# Tasks

## 1. A boat that passes by

- [x] 1.1 `PatrolData`: `passes_by`, `pass_at_s`, `report_flag` (D2, D4); `PatrolLoop.period_s` is the day for it; `CreatureWorld.time_of_day_s`; verify: a unit case for the period at Experiencia 0 and 3
- [x] 1.2 `PatrolRoute`: the day's clock, the missed pass (D3), `_report` from `_respond` and `_raise`, `launch_seen` ignored while away, `reported` signal; verify: unit cases for the pass's states over a day, a landing inside the lap, a squall's end inside it, one report a pass, a new report the next day
- [x] 1.3 `LaunchSight`: away, a boat that passes by sees no launch (D6); verify: unit cases at 14:00 away and at dawn in and out of its light
- [x] 1.4 Content check: a boat that passes by loops with the day (`route_period_s` 720, its pass inside the day), needs no alert lines or `alert_s`, and names a report flag; verify: fixture cases

## 2. The six o'clock launch

- [x] 2.1 `creatures/lancha_de_las_seis.tres` (D1, D5), its apunte row and its album lines (D8); verify: content check clean, the album and apuntes tests
- [x] 2.2 The report's flag line in `hud_text.tres`; verify: a unit case
- [x] 2.3 `test_la_lancha_de_las_seis.gd`: the creature's data and its one rule (lighthouse family only, one boat for four players); the pass on a test island (the built key is the solo test's); never stopping on each trigger; launches; Tania's forecast; verify: passes

## 3. The radio

- [x] 3.1 `CutterTuning.radio_flags`, `radioed`, `spend_radio`; `CutterPass.applied(…, radioed)`; `Crossing.launch` reads and spends the report (D7); verify: unit cases (radioed places the cutter on a crossing whose act is not listed, the flags are spent) and a solo case (the final crossing keeps its one cutter and still spends the report)
- [x] 3.2 `test_la_lancha_de_las_seis_solo.gd` (1 player, offline, through the shell): the pass at dawn, a report and its line, nothing under the keeper's roof, the radioed crossing's cutter and the spent flag; verify: passes
- [x] 3.3 `test_la_lancha_de_las_seis_net.gd`: a client sees the pass, reads the line once, gets the plan's cutter and the cleared flag; verify: passes

## 4. Bot, bands, docs

- [x] 4.1 Run bot: the `RUNBOT lancha` line (D9); verify: a lighthouse run with `--events` (12 careful seeds: the launch passed on 2 of the 7 lighthouse stays, reported none)
- [x] 4.2 Bands (D11): heading the lighthouse, the gulls' tree against this one, the same seeds (and the shipped journey's careful and four-player lanes); record in the design
- [x] 4.3 Docs: `docs/ISLANDS.md` §6 ("Built as", "Not yet"), `docs/BESTIARY.md` (the patrol), `TASKS.md` (the follow-up struck, this change)
- [x] 4.4 Final checks: import twice clean, smoke 0 problems, `openspec validate la-lancha-de-las-seis`, the full suite in CI's three shards
