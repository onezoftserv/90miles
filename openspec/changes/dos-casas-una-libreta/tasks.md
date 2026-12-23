Two pull requests: group 1 (what each computer gave), then groups 2 to 6. The first has nothing of Steam's, changes nothing that anybody sees and is worth having in the first v2 that goes out: whatever is played before it is a past, and of a past played on two copied folders only the greater count is known.

## 1. What each computer gave

- [ ] 1.1 `ThisComputer` (`game/scripts/run/this_computer.gd`, design D4): its file by `OS.get_cache_dir()`, the path given by whoever asks ("" in tests and bots, and in any shell that is not the game itself); a file that cannot be read, cannot be written, or was made by hand. Look once on Windows, on Linux and on an Android phone where it lands.
- [ ] 1.2 `Casas` (`game/scripts/run/casas.gd`, static): which drawer this save goes in, `settle(perfil)`, `held(casas)` (design D9), the table of what has a drawer (D5) with the price of each thing, a past from the totals and the log (D3).
- [ ] 1.3 The section `[casas]` in `Perfil` (`SECTIONS`, `FIELDS`, `_load` with its bounds, `_to_config`), with nothing written while there is no computer and no section; `save` settles what it is about to write, after `PerfilMerge`, by a `_save_held` that a join can use too; `PerfilMerge` keeps the file's `[casas]` and each group's later mark; the marks of D7, with the hour that never goes back; `_full()` of `test_guardado_entero.gd`; the table of `que-viaje-es` 5.1.
- [ ] 1.4 `test_casas.gd` (one player, offline, files only): from v1; points spent; a boost sold; v1 opened in between; the folder copied to another computer and back, played on and not; an older copy put back; the folder deleted; the outside file deleted, and one that cannot be written; two windows on one computer; a clock in 2035 put right; saving twice changes nothing; a run cut and counted again when it ends; a libreta with no run has no past; a save's time with 200 counts, before and after.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The join

- [ ] 2.1 `Perfil.from_config(config)` out of `_load`; `LibretaShare` (`game/scripts/run/libreta_share.gd`): `text(perfil)` and `read(text)` (what never travels, the marks of a whole file, a version that is newer, more than 1 MB), `join(here, box)` by one table with a rule for each name of `Perfil.FIELDS`, `same(a, b)`, `meet(perfil, box, account)` (the table of design D14).
- [ ] 2.2 `DailyLedger`: `house` in a row, given to the rows without one the first time; the join of D8; `close_lost` passes over another computer's; the day's page, the title's button, the month and "Salir solo" with a row of another computer; a kept trip whose date has another's result goes on as a repeated one.
- [ ] 2.3 `RunSave.about` keeps the XP the player set out with, and `Herencia.keep` counts from it (design D11); a file without it.
- [ ] 2.4 `test_dos_casas.gd` (one player, offline; each computer a folder and a name, no Steam): every scenario of the two requirements; design's examples with their numbers; a random history of the model's (`v2-specs/steam/model/`) with a fixed seed, two computers and three, whose totals are what was played; joined twice, in either order, and killed before the save; every name of `FIELDS` has a rule; two pasts; one past played on both sides; a boost on both, bought and sold; two things with the same points; a cross in two halves; an old choice brought by a third; the tin taken on one side; the marks of what is new; the log with one run cut here and ended there, and an old row with no name; the day's trip, one trip in two rows and two trips of one date, in every pair of states, with a table's answer and without; a run left halfway while the join brings XP.
- [ ] 2.5 Import, smoke and GUT pass.

## 3. The box

- [ ] 3.1 `CloudBox` and `SteamCloudBox` (design D1); the shell holds one, and only the game itself gets Steam's.
- [ ] 3.2 `fake_steam.gd` learns `fileExists`, `getFileSize`, `fileRead`, `fileWrite`, `isCloudEnabledForAccount` and `isCloudEnabledForApp`: refuses to write, reads short, two accounts, the cloud off; the six in `steam_names.json`, and read in the add-on with its version of then.
- [ ] 3.3 `GameShell`: read and joined in `_ready` before the title, inside one turn of the file (design D6); written after a run's end and as the game closes, whichever way it closes, from the file read again (design D2 and D12).
- [ ] 3.4 Import, smoke and GUT pass.

## 4. What is seen

- [ ] 4.1 The two questions, by the rules of the account's (`logros-en-steam` D6), and at most one a start that opens by itself: the shell keeps that it has asked. The title is not made again after an answer, which would lose the line about a crash and the focus: its plate, its buttons and the news are filled again.
- [ ] 4.2 `SettingsScreen`: the box (design D16), hidden in a run and in every other copy.
- [ ] 4.3 `Logros` from before and the day's results that wait stay where they are until there is an answer (design D13).
- [ ] 4.4 Every text in `en_menus.json`, `build_po.py`, the consts in `test_el_ingles.gd`'s list; «un viaje» and "one run"; the rows in `docs/JOKES.md`.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. Tests

- [ ] 5.1 `test_dos_casas_solo.gd` (exactly 1 player, through the shell, with the pretend Steam): a new laptop; both windows of Steam's answered each way; power gone between the libreta and the box; opened and closed without a write; an empty libreta that writes nothing; the cloud off; Steam closed; a box cut short; a box of a newer version; each question with each answer, Esc and the start after, a press in its first half second, a run played before answering; the account's question and then no second one; a brother's account that shares nothing; the box in Ajustes both ways, after a start that had asked; the news once, with one run and with eight; with a run waiting on the title, after a crash, and on a first launch with and without a libreta in the box.
- [ ] 5.2 `test_dos_casas_net.gd`: a guest whose part of a run is not in the box; host and guest with an account each.
- [ ] 5.3 `test_title_screen.gd`, `test_menu_windows.gd`, `test_el_mando_entero.gd` (the questions and the box with a pad alone), `test_dos_ventanas.gd`, `test_guardado_entero.gd`, `test_lo_que_toca_hoy.gd`, `test_la_cola_de_hoy_solo.gd`, `test_lo_que_toca_al_grupo_net.gd`, `test_logros_en_steam_solo.gd`.
- [ ] 5.4 Import, smoke and GUT pass.

## 6. By hand, with two computers, and documents

- [ ] 6.1 On Steam's site, for the game and for its test app: the quota, no Auto-Cloud path, Dynamic Cloud Sync off, the cloud for developers only until 6.2 is done, saved **and published** (design D19). `docs/release/steam.md` tells the owner where each is.
- [ ] 6.2 With one account on two computers, `cloud_log.txt` open: (1) played on one and then the other, with internet; (2) both offline, then connected, Steam's window answered each way; (3) the plug pulled after a run; (4) Steam closed by force, and the game alone; (5) a computer put to sleep in the game while the other plays; (6) the game opened with Steam in offline mode: whether what was written goes up later; (7) a Steam Deck, and whether its name outlives an update; (8) the folder deleted on one; (9) two accounts on one Windows user, the second with a developer's licence for the game or it sees nothing. Write down what Steam did in each, in `docs/release/steam.md`.
- [ ] 6.3 Last: the switch for developers off, published, and the box looked at with an ordinary account.
- [ ] 6.4 `docs/release/faq.es.md` and `faq.en.md`, the page about the saves, one paragraph more. «¿Juegas por Steam en dos computadoras? Lo tuyo se junta solo: viajes, puntos, recuerdos y álbum. Si Steam te pregunta con qué archivo te quedas, escoge el de la nube: lo de aquí ya está guardado aparte. El viaje a medias no viaja: te espera en la computadora donde lo dejaste. Y pa' empezar de cero, cierra el juego, borra la carpeta en cada una y, donde te pregunte, escoge «Empezar de cero».» / "Do you play on Steam on two computers? What's yours comes together by itself: runs, points, keepsakes and album. If Steam asks which file to keep, pick the one in the cloud: what you have here is already kept separately. A run left halfway doesn't travel: it waits on the computer where you left it. And to start from scratch, close the game, delete the folder on each computer and, where it asks, pick "Start from scratch.""
- [ ] 6.5 `docs/v2/steam.md` (change 9 built), `docs/PLAYTEST.md`, `tasks/dos-casas-una-libreta.md`.
- [ ] 6.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
