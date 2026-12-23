## 1. The kind

- [ ] 1.1 `RunKind`: the four kinds, `KEYS`, `of`, `date`, `run_id` (the seed when there is none), `brings`, `counts`, `facts(kind, date, id) -> Dictionary`, `new_id() -> int`.
- [ ] 1.2 `kind`, `date` and `run_id` in `CoopSession.WORLD_STATE_TYPES`.
- [ ] 1.3 `GameShell.next_run`: read and emptied in `_build_run`; the kept run first, then its seed, then the dice. Level 0 unless the run brings. The three facts go into `world_state` before the first island is made.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. In

- [ ] 2.1 `RecuerdosKeeper.bring` on the host and `CoopSession.request_carried`: words for every kind, things only for a run that brings.
- [ ] 2.2 `AlbumKeeper.attach` and `GameShell._on_world_state`: the quicker notes. `AnimoPlaces.place_remembered`: the cross. `RunTrail.standing()`: the kind and the date of a run that is not normal (design D12).
- [ ] 2.3 Import, smoke and GUT pass.

## 3. Out

- [ ] 3.1 `LibretaKeeper.close_run` and `RecuerdosKeeper.close_run` in the order of design D4; `run_key` from `run_id`; `AlbumKeeper.close_run` counts for the summary always and keeps kills only when the run counts.
- [ ] 3.2 `Finales.close_run` behind `counts`; `AnimoPlaces._remember` behind `brings`, and in `visited` only its `clear_cruz()`: the line that a visited cross writes in the libreta stays in every kind (a teammate who fell in this run has a cross too).
- [ ] 3.3 `Herencia.keep(perfil, body, landed, brought)`; `seed` in `Perfil.LOG_NUMBERS` and `RecuerdosKeeper.log_details`.
- [ ] 3.4 `RunSummary.counted: bool = true`; `SummaryScreen` shows the one line instead of the box, the prizes and the points; `JourneyStrip` compares with nothing (design D11); its English in `en_menus.json`, `build_po.py`, and the const in `test_el_ingles.gd`'s list.
- [ ] 3.5 `LibretaKeeper.counts_now` is false in a run that does not count, so the question of the run menu and `GameShell._add_up_cut` (`irse-tambien-cuenta`) take it for one on its first island. A dead guest's line does not look at it: for them, when `counted` is false, `PauseMenu._guest_line` returns «Sales de la partida. Este viaje no suma.» / "You leave the game. This run doesn't count." (with its English and a case in 5.3).
- [ ] 3.6 Import, smoke and GUT pass.

## 4. Kept

- [ ] 4.1 `RunSave.about` and its key in the file, `run["about"]` in both `worst()`, `FORMAT` 1 or 2 by the kind, `_reads` takes both. `RunSaveKeeper` fills it from `RunKind`.
- [ ] 4.2 Import, smoke and GUT pass.

## 5. Tests

- [ ] 5.1 `test_que_viaje_es_solo.gd` (exactly 1 player, offline, through the shell): for each kind, a full profile, a run that lands, one that dies and one given up; every field of `Perfil.FIELDS` before and after against a table in the test that names each field once. A normal run gives the same profile as before this change (the values written down from main).
- [ ] 5.2 The same file: a veteran's practice in a daily; the clave after a normal run leaves the log's newest entry alone; "Otra vez" after `next_run` was used starts a normal run; an unknown kind; a clave that dies at mile 27 on a profile whose best is 40 (no «Primera marca», no flag); a teammate's cross visited in a clave writes its line.
- [ ] 5.3 `test_que_viaje_es_net.gd`: a guest with a full profile in a clave and in a daily (no keepsake, no practice, no plant, level 0, slow notes; known by Ramón); a joiner half way; a guest's profile after a clave.
- [ ] 5.4 `test_que_viaje_es_guardado.gd`: a kept clave goes on as a clave after two islands; a file without `about` opens as normal; v1's `_reads` (copied into the test) refuses a kept clave and takes a normal run; the party's file the same.
- [ ] 5.5 `test_la_bitacora.gd`, `test_dos_ventanas.gd` (two runs of one seed are two), `test_run_summary.gd`.
- [ ] 5.6 Import, smoke and GUT pass.

## 6. Documents and checks

- [ ] 6.1 `docs/GAME_DESIGN.md` §14: the table of design D1 in words. `docs/release/README.md`: the first release that carries this names no older copy.
- [ ] 6.2 `tasks/que-viaje-es.md`; `docs/v2/daily-seeds-challenges.md` (built).
- [ ] 6.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
