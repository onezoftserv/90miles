## 1. The file, the reading and the keeping

- [ ] 1.1 `LogroData` and the content type `logros`; the two counts of `test_data_classes.gd`; `test_content_validator.gd` checks each file as "The logros" says, and that no two stand at one place of the list.
- [ ] 1.2 `Logros` (design D2) with each kind of reading, against the rules that exist: `Recuerdos.progress` for a tag killed, `LoVisto.count` for the ways, `Finales.seen`, `Perfil.album_listing`, the days of `lo-que-toca-hoy` (one date in both rows, given up, closed with no number, joined halfway, finished another day).
- [ ] 1.3 The section `[diplomas]`: `Perfil` (`SECTIONS`, `FIELDS`, read, written only when there is something), `PerfilMerge.LISTS`, `_full()` of `test_guardado_entero.gd`, the table of `que-viaje-es`.
- [ ] 1.4 `LifetimeCounts` adds `neighbour_<id>` (design D15), tested in `test_lo_vivido_cuenta.gd`: each of the three answers, and a run with `vecino:visto` and `vecino:vuelve:bote` alone, which met nobody.
- [ ] 1.5 `resources/logros/`: the 27 files with every text of `lines.md`. Without `lo-que-toca-hoy`, `las-medidas` or `vecinos-de-mar` built, theirs are left for whichever comes last.
- [ ] 1.6 Import, smoke and GUT pass.

## 2. Won and told

- [ ] 2.1 The three calls (design D3), each saving once; `logros_found`, and what takes an id out of it.
- [ ] 2.2 `RunPrize.logros`, `Kind.LOGRO` last in `Kind` and in `title()`, `Logros.tell`; `PrizeRow`'s label; the plates; the one that completes the list, on a plate and on another prize; the row's test with one name, with two and with four, in both languages and both sizes of letter; `prize_lines()` of the summary says them too, for the tests and the bot.
- [ ] 2.3 The badge: title, summary, the page's button and rows.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. The side of Recuerdos

- [ ] 3.1 `LogrosPage` after `LoVistoPage`; `PageSide.LOGROS`; the fifth button and its picture; the focus; the note at the foot in its three ways; "Letra grande".
- [ ] 3.2 The phone: `FingerMenus._recuerdos` hides the left column on this side too, and the page's buttons are 96 px at least.
- [ ] 3.3 The two sheets (design D16), by the rows of `docs/v2/art/los-logros.md`: copied to `assets/art/ui/` as they are, their line in the `License.txt` of the folder.
- [ ] 3.4 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list.
- [ ] 3.5 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_los_logros.gd`: each of the 27 with a profile one short of it and one that has it; the hidden ones and the ones that wait; the same favour five times; the album with an id that no longer exists; ten days given up, ten that ended, one date alone and in a group; a count that goes down; a rule that changes; an id with no file.
- [ ] 4.2 `test_los_logros_solo.gd` (exactly 1 player, offline, through the shell): a first run that drowns, a landing, the third raft with the knot open and closed, dolphins as the eighth way, the fifteenth run, the fourth ending; a clave with the fortieth creature; a run given up on island 1 and on island 3; the window closed, which ends no run, and the logro told once when that run does end; the fortieth creature in a run left for another day; a v1 profile with twenty runs, its title, its page, the second time; the bag changed on the page; "Reducir destellos".
- [ ] 4.3 `test_los_logros_net.gd`: host and guest each win their own; a guest whose line drops, who goes back in and who does not; one who joined halfway; one dead before the landing, and what they read; a guest who closes the window after a cut, and finds it at the title; a guest who goes from a cut run into another.
- [ ] 4.4 `test_dos_ventanas.gd`, `test_guardado_entero.gd`, `test_la_vitrina.gd`, `test_a_la_medida_del_dedo.gd`, `test_el_mando_entero.gd`, `test_run_summary.gd`, `test_el_espanol_parejo.gd`, `test_de_tu_a_tu.gd`, `test_mijo_y_mija.gd` (it comes with `mijo-y-mija`, #646) with the new page and the new texts; the lengths of `lines.md`.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Measure, documents and checks

- [ ] 5.1 `career.gd` prints what each run of a career wins. Three careers of the bot (careful, middling, novice, 20 runs each): in which run each comes, and that no summary brings more than four plates.
- [ ] 5.2 Looked at in both languages at 640×360, with the large letters, with a pad and on the phone's size: a new profile, a half-full one, all of them; a summary with a name on a prize, two names, a plate.
- [ ] 5.3 `docs/GAME_DESIGN.md` §14, `docs/CONTENT_MANIFEST.md` (a type more), `docs/v2/steam.md`, `docs/JOKES.md`, `tasks/los-logros.md`.
- [ ] 5.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
