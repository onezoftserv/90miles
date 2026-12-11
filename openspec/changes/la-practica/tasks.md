# Tasks: la-practica

## 1. Data
- [x] 1.1 `PracticaTuning` (`game/scripts/crafting/practica_tuning.gd`, no defaults) and `game/resources/practica_tuning.tres`: levels 10 / 30 / 60 / 100 / 150, event XP, 7 or 8% a level, caps 5 and 3, start 1, `trap_catches`, names, lines
- [x] 1.2 `problems()` checks the numbers and words

## 2. The component
- [x] 2.1 `Practica` (`game/scripts/crafting/practica.gd`), a child of every `Oficio`, made on every peer beside Sabor
- [x] 2.2 `Oficio.set_background` seeds the background's own skills (host)
- [x] 2.3 `practise` (host only), caps, `leveled` signal
- [x] 2.4 `CoopSession.tell_practica` / `receive_practica` (authority only), sent on change, on the background and on `join_state_sent`; kept for a body not yet spawned

## 3. Practice events (host, where the action completes)
- [x] 3.1 Construcción: `Crafter.crafted` (bench, ground, site; vessel; mend or fitting)
- [x] 3.2 Pesca: `HandWork._cast`, `CrossingTroll._land`, `Nasa` take, `WorldItem` harvest of a `trap_catches` item
- [x] 3.3 Medicina: `ItemUser.use` (an item tagged MEDICINE; a revive that stood somebody up)
- [x] 3.4 Navegación: `Crossing._finish`, each rider alive

## 4. Effects
- [x] 4.1 `Crafter.recipe_time` × `Practica.work_factor` (Mecánico 2.14 at level 1, 2.70 at level 5)
- [x] 4.2 Cast hold and la nasa's odds (`Nasa.bait_luck`)
- [x] 4.3 Health of a medicine (a copy of the effect; the item file untouched)
- [x] 4.4 `Crossing.throw_in` energy

## 5. Feedback
- [x] 5.1 Notice row line from `RunHud._bind_local`, local player only, quiet states silent
- [x] 5.2 One row in the run menu (`PauseMenu`, `%Practica`), 232 px

## 6. Tests
- [x] 6.1 `test_la_practica.gd` (17 cases, all with exactly 1 player offline; one through the shell that earns a level by real bench crafts, sees the shorter craft, the notice and the menu row)
- [x] 6.2 `test_la_practica_net.gd` (3 cases: every peer hears the levels and only the owner reads the line; a client cannot grant itself XP; a revive is the reviver's practice and a late joiner hears the levels)
- [x] 6.3 Test-first, honestly: the component and tuning were written first, then `test_la_practica.gd`, then the hooks, effects, notice and menu row. Seen failing before the hooks existed: 11 of the 17 cases (bench craft, Mecánico numbers, vessel and mend, medicine, crossing, stern line, cast, la nasa, lobster, the solo shell case, the row's width). The 6 data and component cases passed on their first run, and so did all 3 net cases, which were written after the code: none of those was seen failing. Two unit cases were then corrected for the default Pescador background of a shell player (the cast and la nasa cases), and the row's short names were cut after the width case measured 312 px.
- [x] 6.4 Re-pinned 2026-12-11 (la-practica): `test_enredado.gd` (the default Pescador's cast hold is 5 / 1.08 s) and `test_recetas_de_oficio_solo.gd` (a Médico's suero heals 10.8)
- [x] 6.5 Import (0 errors), smoke (0 problems), and 127 existing test files that touch the changed code, each run alone: all pass after 6.4
- [ ] 6.6 Full GUT (the lead runs it)

## 7. Not done
- [ ] 7.1 Host and client by hand; the Godot MCP run
- [ ] 7.2 Read the three roguelikes once `reference/` is cloned and name files and functions in design.md
- [ ] 7.3 XP for every worker of a shared build (design.md "Not done")
- [ ] 7.4 The effect line shows the practised health
- [ ] 7.5 Events for Ánimo, Sigilo and Combate; carry-over between runs
- [ ] 7.6 Run bot on the new numbers; `TASKS.md` (not edited in this change, by instruction)
