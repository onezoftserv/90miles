Two pull requests: group 1 (what each computer gave), then groups 2 to 6. The first has nothing of Steam's, changes nothing that anybody sees and is worth having in the first v2 that goes out: whatever is played before it is a past, and of a past played on two copied folders only the greater count is known.

## 1. What each computer gave

- [ ] 1.1 `Casas` (`game/scripts/run/casas.gd`, static): `machine` ("" in tests and bots, set by the shell: design D4), `settle(perfil)`, `held(casas)`, the table of what has a drawer (D5), the past's name, `new_name()`.
- [ ] 1.2 The section `[casas]` in `Perfil` (`SECTIONS`, `FIELDS`, `_load` with its bounds, `_to_config`), with nothing written while `machine` is "" and there was none; `save()` settles what it is about to write, after `PerfilMerge`; `PerfilMerge` keeps the file's `[casas]` and each group's later mark; the marks of D7, with the hour that never goes back; `_full()` of `test_guardado_entero.gd`; the table of `que-viaje-es` 5.1.
- [ ] 1.3 `test_casas.gd` (one player, offline, files only): from v1; points spent; a boost sold; v1 opened in between; the folder copied to another `machine`; two windows on one computer; a clock in 2035 put right; saving twice changes nothing; a run cut and counted again when it ends; a save's time with 200 counts, before and after.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The join

- [ ] 2.1 `Perfil.from_config(config)` out of `_load`; `LibretaShare` (`game/scripts/run/libreta_share.gd`): `text(perfil)` and `read(text)` (what never travels, the marks of a whole file, a version that is newer, more than 1 MB), `join(here, box)` by one table with a rule for each name of `Perfil.FIELDS`, `same(a, b)`, `meet(perfil, box, account)` (the table of design D14).
- [ ] 2.2 `DailyLedger`: `house` in a row, given to the rows without one the first time; the join of D8; `close_lost` passes over another computer's; the day's page and "Salir solo" with a row of another computer; the file here goes when another's has ended.
- [ ] 2.3 `test_dos_casas.gd` (one player, offline; each computer a folder and a `machine`, no Steam): every scenario of the two requirements; design's examples with their numbers; a random history of the model's (`v2-specs/steam/model/`) with a fixed seed, two computers and three, whose totals are what was played; joined twice, in either order, and killed before the save; every name of `FIELDS` has a rule; two pasts; one past played on both sides; a boost on both; the cross as one thing; the tin taken on one side; the marks of what is new; the log with one run cut here and ended there; the day's trip in its six pairs, and one that came from a table.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. The box

- [ ] 3.1 `CloudBox` and `SteamCloudBox` (design D1); the shell holds one, and only the game itself gets Steam's.
- [ ] 3.2 `fake_steam.gd` learns `fileExists`, `getFileSize`, `fileRead`, `fileWrite`, `isCloudEnabledForAccount` and `isCloudEnabledForApp`: refuses to write, reads short, two accounts, the cloud off; the six in `steam_names.json`, and read in the add-on with its version of then.
- [ ] 3.3 `GameShell`: read and joined in `_ready` before the title, under the file's turn; written after a run's end and as the game closes, whichever way it closes (design D12).
- [ ] 3.4 Import, smoke and GUT pass.

## 4. What is seen

- [ ] 4.1 `TitleScreen`: the two questions after the account's (at most one), the news in the goal's plate; showing the title again after an answer, with the focus where it was.
- [ ] 4.2 `SettingsScreen`: the box (design D16), hidden in every other copy.
- [ ] 4.3 `Logros` waits for the question of the two libretas (`logros-en-steam` D5).
- [ ] 4.4 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list; «un viaje» and "one run"; the rows in `docs/JOKES.md`.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Tests

- [ ] 5.1 `test_dos_casas_solo.gd` (exactly 1 player, through the shell, with the pretend Steam): a new laptop; both windows of Steam's answered each way; power gone between the libreta and the box; opened and closed without a write; the cloud off; Steam closed; a box cut short; a box of a newer version; each question with each answer, Esc and the start after; the account's question and then no second one; a brother's account that shares nothing; the box in Ajustes both ways; the news once, with one run and with eight; with a run waiting on the title and on a first launch.
- [ ] 5.2 `test_dos_casas_net.gd`: a guest whose part of a run is not in the box; host and guest with an account each.
- [ ] 5.3 `test_title_screen.gd`, `test_menu_windows.gd`, `test_el_mando_entero.gd` (the questions and the box with a pad alone), `test_dos_ventanas.gd`, `test_guardado_entero.gd`, `test_lo_que_toca_hoy.gd`, `test_lo_que_toca_al_grupo_net.gd`, `test_logros_en_steam_solo.gd`.
- [ ] 5.4 Import, smoke and GUT pass.

## 6. By hand, with two computers, and documents

- [ ] 6.1 On Steam's site: the quota, no Auto-Cloud path, Dynamic Cloud Sync off, the cloud for developers only until 6.2 is done (design D18). `docs/release/steam.md` tells the owner where each is.
- [ ] 6.2 With one account on two computers, `cloud_log.txt` open: (1) played on one and then the other, with internet; (2) both offline, then connected, Steam's window answered each way; (3) the plug pulled after a run; (4) Steam closed by force; (5) a computer put to sleep in the game while the other plays; (6) the game opened with Steam in offline mode: whether what was written goes up later; (7) a Steam Deck, and what its computer's name is after an update; (8) the libreta deleted on one; (9) two accounts on one Windows user. Write down what Steam did in each, in `docs/release/steam.md`.
- [ ] 6.3 `docs/release/faq.es.md` and `faq.en.md`, the page about the saves, one paragraph more. «¿Juegas por Steam en dos computadoras? La libreta se junta sola: viajes, puntos, recuerdos y álbum. Si Steam te pregunta con qué archivo te quedas, escoge cualquiera, que aquí no se bota na'. El viaje a medias no viaja: te espera en la computadora donde lo dejaste. Y pa' empezar de cero, borra la libreta en cada una y escoge «Empezar de cero».» / "Do you play on Steam on two computers? The libreta puts itself together: runs, points, keepsakes and album. If Steam asks which file to keep, pick either one; nothing gets thrown out here. A run left halfway doesn't travel: it waits on the computer where you left it. And to start from scratch, delete the libreta on each computer and pick "Start from scratch.""
- [ ] 6.4 `docs/v2/steam.md` (change 9 built), `docs/PLAYTEST.md`, `tasks/dos-casas-una-libreta.md`.
- [ ] 6.5 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
