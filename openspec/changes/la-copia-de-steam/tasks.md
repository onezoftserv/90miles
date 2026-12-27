Three pull requests: groups 1 to 3 (the copies looked at, the add-on fetched, the Steam copy built), group 4 (Steam in the game), groups 5 to 7 (played, sent, told). The first two are worth having alone.

## 1. Before writing any of it (a person, on a computer that may reach the add-on's pages)

- [ ] 1.1 Look for a newer 4.24.x and for new advisories. Download GodotSteam 4.24.x, the GDExtension plugin (its two addresses are in the project files, `steam-api.md`): the zip from the add-on's releases page and from Godot's store, compare the two byte by byte, write bytes and SHA-512 down (design D3, D5).
- [ ] 1.2 Read inside: the folder, the `.gdextension` file (the names of its libraries, its `[dependencies]`), the licences (GodotSteam's, and godot-cpp's if its code is in the library), what else is there. Clone its source at that tag and answer the questions left open in `steam-api.md` that this change needs: does the start with no number and no Steam write an ERROR line; may it be called with Steam closed without waiting; how many arguments `overlay_toggled` has.
- [ ] 1.3 In a throwaway copy: put it in, import twice on a Linux machine with no Steam, run the smoke test, and then a script of a few lines that calls `steamInitEx()` with no Steam: how long it takes, what it answers, what it writes. The same in a program exported by hand, on Windows with Steam closed. If an ERROR line comes, note its exact words and who wrote it (design, Risks).
- [ ] 1.4 With any Steam account, in any game's discussions: how many letters a post takes, and whether it takes a file (write it, do not send it). If it is fewer than 16,000 letters, `FaultReport.LONGEST` goes down to what fits, in every copy; if a post takes no file, LEAME-STEAM names only «Copiar». Steam's pages are closed to the machines this was written on, and players name figures from 1,000 to 10,000; the report of an hour's run has some 12,000.

## 2. The copies are looked at

- [ ] 2.1 `steam_folder.py` (design D6): the list for each target, the faults by name, of the export's folder and of the zip; `build.py` asks it for Windows, Linux and every Android target.
- [ ] 2.2 `pack()` takes several files beside the program; its test and the ones that read the zip's names.
- [ ] 2.3 `exclude_filter` in the three presets, `.gitignore`; a test that the three have it and that `project.godot` has no line of the add-on's.
- [ ] 2.4 `test_build.py`: a zip with a library too many, with `steam_appid.txt`, with a wrong name; the folder of a plain copy with `steam_api64.dll` beside the program; an .apk and an .aab with a library of Steam's; the plain zip as it is today.

## 3. The Steam copy

- [ ] 3.1 `steam_addon.json`, `steam_addon.py` with its test (a small false zip, no network): a good sum, a bad one, a kept one with a byte changed, `--from`, `STEAM_ADDON_URL` first, and an empty one as if it were not there, no answer, an entry that would land outside; the sums of the two libraries.
- [ ] 3.2 `build.py --for steam` (design D1 to D3): its own temporary copy, the tag, the filter, GodotSteam's licence in LICENCIAS; `--ref` of a commit with no pin is refused with a clear line, and one of a commit whose pin and names are not today's is judged by its own; `--for windows --for steam` in one command.
- [ ] 3.3 `LEAME-STEAM.txt`, the lobby's line, the sentence of «Contar un fallo» and the guides' last part, as they are in `lines.md`; the two lines under GodotSteam's licence; the point of LICENCIA.txt that is left out; the tests that read LEAME.txt read this one too (the menus' words, the folder of saves); the English in `tools/text/en_menus.json`, and `en.po` written again by `build_po.py`; the old line's row in `phone_words.gd` goes.
- [ ] 3.4 `steam_names.json`, `steam_names.gd` run in the editor with the add-on; the Python test that finds each name the game calls (design D12).
- [ ] 3.5 Import, smoke, GUT and the Python tool suites pass with no add-on on the machine.

## 4. Steam in the game

- [ ] 4.1 `SteamLink` (design D9 to D11) and `SteamLink.over(fake)` for tests; `fake_steam.gd` with the start in its four answers, `run_callbacks`, `loggedOn`, `getSteamID`, `getPersonaName`, `getServerRealTime`, `overlay_toggled`, `steam_shutdown`.
- [ ] 4.2 The shell asks for it once, just before `RunTrail.attach`; the line in the log after the computer's (design D14), and in `test_contar_un_fallo.gd` that no account and no name is in it.
- [ ] 4.3 `test_steam_link_solo.gd` (exactly 1 player, offline): a copy without the tag never looks for the singleton; the tag without the add-on; each of the four answers; one start however many ask; callbacks in the pause; Steam closing in a run; the clock before a line, with one, after it drops with the computer a day off, and at 0; a name with markup in it given as it came.
- [ ] 4.4 `test_steam_link_net.gd`: host and guest with two links, each its own account; the stamp is the same with and without a Steam.
- [ ] 4.5 Import, smoke and GUT pass.

## 5. It is played

- [ ] 5.1 `player.gd` says what the program is (design D15); `check.py` asks it of the kinds of zip it plays, and `steam_folder.py` of the zip; `--steam-app`. Tried once with `--with` a release made before this change.
- [ ] 5.2 `--beside` (design D16).
- [ ] 5.3 `steam.yml` (design D17); `test_build.py`: the same Godot and templates as the others, actions pinned, the paths that start it, no secret but the add-on's address.
- [ ] 5.4 The copy played once on GitHub's Windows machine (`closed`), and on a computer with Steam open: without the number (`refused`) and with `--steam-app 480` (`ready`).

## 6. It is sent

- [ ] 6.1 `steam_upload.py` (design D18) with its test: the folder, the script read back, the wrong zip, no number given.
- [ ] 6.2 `docs/release/steam.md`, for the owner. Once, before the first sending: the depot and the package it goes in; the launch option, exactly `90 Millas.exe`, Windows, 64 bits; the branch `prueba` with its password; Publish. Then: where Valve's program is, the first sign-in, one line to run, how to give the test branch to a friend, how to make it public. Only what Valve's open pages say.
- [ ] 6.3 With the account: sent once with `Preview`, once for real to `prueba`, and opened from Steam on another computer.

## 7. By hand, with an account, and documents

- [ ] 7.1 (1) Steam open: `ready`, and Steam says that the game is being played; (2) Steam closed, then offline mode, then a second account without the game: what each answers and how long the title takes; (3) opened from its folder; (4) Steam closed halfway through a run; (5) Steam's window over the game with both pictures (the normal and the one for old cards); (6) what antivirus, and a Windows 11 with Smart App Control on, say of the program and of the two libraries; (7) the report of an hour's run, pasted whole in the game's discussions.
- [ ] 7.2 `docs/v2/steam.md` (change 3 built), `docs/release/README.md` (which zip is which), `docs/PLAYTEST.md`, `tasks/la-copia-de-steam.md`.
- [ ] 7.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
