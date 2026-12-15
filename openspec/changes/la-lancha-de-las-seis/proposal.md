# Proposal: la-lancha-de-las-seis

## Why

`docs/ISLANDS.md` §6 gives the lighthouse key one threat besides the gulls: "Few. This is the breath before the far chains. One patrol passes at dawn and does not stop." `el-faro` left it out, so as built "the patrol never comes", and the key's "Not yet" line and `TASKS.md` still list "the dawn patrol pass". The keeper's house row adds "Safe at night: patrols leave her alone."

A patrol on the lighthouse must stay a breath: no squad, no search, no capture on the key. But a boat that only goes by is scenery, and players learn to ignore it in one run. This change gives it one cost, paid later: it does not stop, but it has a radio.

## What Changes

- **La lancha de las seis.** A new patrol creature, `lancha_de_las_seis`, drawn and heard as the patrol boat. Its spawn rule puts one on every lighthouse key, standard or dark, whatever the party's size.
- **It passes by once a day.** Its loop is the day. At 06:00, when dawn starts, it shows on the horizon for 15 s. It then makes one fast lap of 45 s round the island, its searchlight still on in the grey light, and goes away until the next dawn. A party that lands in the middle of a pass, or a squall that lifts during one, means no pass that day: it never comes into sight unannounced.
- **It never stops.** Being seen by it means what being seen by a patrol means: the beam on someone who is not hidden for 2 s, a swimmer within 6 tiles, a fire's smoke near the shore, a loud noise, or a launch in its sight. But it never locks, searches, chases or lands a squad. Once a pass, its loudhailer calls a radio report and it goes on: "Lancha 26 a base: movimiento en el cayo del faro. Continuamos el recorrido."
- **The radio.** The report sets the run flag `lancha_seis_aviso`, and every player reads its line once: "La lancha de las seis siguió de largo, pero los vio…". The next crossing the party launches meets the cutter whatever act it closes, and the report is spent. The cutter is the one that closes the coast, with the same warning, sweep, chase and ram, and the same answers: tie down, or paddle to the dark side.
- **Hiding works as with any patrol.** Under the keeper's roof ("patrols leave her alone"), in the scrub crouched, out of the water, no fire on the beach and no launch while it passes. Away, it sees no launch at all: the key's launches stay free the rest of the day.
- **Forecast.** Tania's patrol badge counts down to the next six o'clock, because the boat's loop is the day.
- **Run bot.** No new rule. It already takes cover from a lit boat, waits while a boat would see its launch and answers the cutter. A `RUNBOT lancha` line counts passes, reports and radioed cutters for the bands.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `guardacostas-stealth`: ADDED "A boat that passes by" (a patrol whose loop is the day: one pass from its hour, never stopping, a report once a pass, no launch seen while away) and "The six o'clock launch" (the lighthouse key's pass at dawn, its light in the grey, its report).
- `crossing`: ADDED "The radio brings the cutter" (the first crossing after a passing boat's report meets the cutter whatever act it closes, and spends the report).

## Impact

- Code: `PatrolData` (`passes_by`, `pass_at_s`, `report_flag`), `PatrolRoute` (the day's clock, the missed pass, the report), `PatrolLoop.period_s` (the day for a boat that passes by), `CreatureWorld.time_of_day_s`, `LaunchSight` (away, it sees no launch), `CutterTuning` (`radio_flags`), `CutterPass.applied` (radioed), `Crossing.launch` (reads and spends the report), `ContentValidator` (a boat that passes by never alerts and loops with the day).
- Data: `creatures/lancha_de_las_seis.tres` (new), `cutter_tuning.tres` (`radio_flags`), `hud_text.tres` (the flag's line), `apuntes.tres` (its note).
- Run bot: `tests/helpers/run_bot.gd` and `tests/manual/run_bot_table.gd` (the `RUNBOT lancha` line).
- Tests:
  - New: `test_la_lancha_de_las_seis.gd` (data, the pass, never stopping, launches, the cutter), `test_la_lancha_de_las_seis_solo.gd` (one offline player through the shell: the pass at dawn, a report and its line, hidden under the roof, the radioed crossing) and `test_la_lancha_de_las_seis_net.gd` (a client sees the pass, the line and the cutter).
  - Updated: none. No existing test pins a count the launch changes: the full suite passed unchanged.
- Docs: `docs/ISLANDS.md` (the lighthouse's "Built as", "Not yet" emptied), `docs/BESTIARY.md` (the patrol), `TASKS.md`.
- No new art or sound (the patrol boat's), no new autoload, nothing in `backend/`.
