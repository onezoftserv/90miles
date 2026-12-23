## 1. The seam

- [ ] 1.1 `LogroMirror`; `GameShell.logro_mirror`, picked by feature tag and polled, the base one in any shell that is not the game itself.
- [ ] 1.2 `Logros.missing`; the calls of design D2, after the saves of `los-logros`.
- [ ] 1.3 The section `[tiendas]`: `Perfil` (`SECTIONS`, `FIELDS`), `PerfilMerge.LISTS`, `_full()` of `test_guardado_entero.gd`; at most 8 entries a list, the oldest out; the table of `que-viaje-es` 5.1 (no run changes either, only the title's question does).
- [ ] 1.4 The question on the title (design D6) and `ConfirmBox`'s deaf first moment, for keys, pad, mouse and finger; its texts in `en_menus.json`, `build_po.py`.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Steam

- [ ] 2.1 `SteamLogros` (design D3), which reaches Steam only through what `la-copia-de-steam` gives.
- [ ] 2.2 `fake_steam.gd` learns `getAchievement`, `setAchievement`, `storeStats` and `user_stats_stored`: refuses, answers late, does not know a name.
- [ ] 2.3 The list of names that `build.py` looks for in the add-on gets these four.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. The store's page

- [ ] 3.1 `tools/build/steam_logros.py` and `test_steam_logros.py` (design D7): both lists read back (`true` and `false`, two rows of words a logro), 27 pictures of 256×256 with their names, a missing text, a bad id. Read Valve's open page again for the columns.

## 4. Tests

- [ ] 4.1 `test_logros_en_steam_solo.gd` (exactly 1 player, with the pretend Steam): twelve from before; Steam ready late; closed and open the next day; a refused `storeStats`, tried again, and once more on closing; a name it does not know; Steam with more than the profile; nothing cleared, ever; a run that gives one.
- [ ] 4.2 The question: the first account, the same one, another one with each answer, Esc and a logro won after it, with a run waiting on the title, on a first launch, over another window, a press in its first half second; "Son míos", and everything is there at once; an empty profile with another's account in its list; a profile of v1 at its first title with the question standing, and Steam gets nothing; a refused account that wins two later, and the owner who gets them too.
- [ ] 4.3 `test_logros_en_steam_net.gd`: host and guest, each to their own account.
- [ ] 4.4 Import, smoke and GUT pass.

## 5. By hand, with an account, and documents

- [ ] 5.1 On Steam's site, before the upload: English and both kinds of Spanish set up, and "Automatically generate unachieved icons" not ticked (each logro brings both of its pictures); `docs/release/steam.md` says where. With the lists uploaded and published on the game's own number: (1) one logro won in a run shows Steam's pop-up in the copy uploaded to Steam; (2) a profile with 20 of them, how the first start looks; (3) Steam offline and back; (4) two accounts on one computer; (5) the longest name and text in the pop-up, in English and in Spanish.
- [ ] 5.2 `docs/v2/steam.md` (built), `tasks/logros-en-steam.md`.
- [ ] 5.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
