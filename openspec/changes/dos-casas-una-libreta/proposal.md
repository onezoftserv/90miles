> v2. Change 9 of `docs/v2/steam.md`, the last one of that plan. Needs `la-copia-de-steam` (who starts Steam) and `logros-en-steam` (whose the libreta is); it changes what `lo-que-toca-hoy` says of its days in the profile. It also joins what `lo-que-toca-al-grupo`, `la-cola-de-hoy`, `quien-es-el-ultimo` and `la-lata` keep there: if one of them is not built yet, its rule and its test are left to whichever comes last. The part inside the profile (group 1) can be built before the others and is worth having in the first v2 that goes out. Written on 2026-12-23 against main at `95a8384c8`; check the file names again before starting.

## Why

Whoever plays on Steam and has two computers expects their game on both. Steam can carry a file from one to the other, and that is the danger: it carries it **over** the one that is there. Our libreta is a list of what happened and a pile of counts. Put one over the other and what was played on the sofa is gone, with no line anywhere to say so. Add them up and the first ten runs count twice.

And two computers that have not talked are no rare case. One evening without internet is enough, or a laptop shut before Steam had finished.

## What Changes

- **One libreta, on every computer where the player's Steam account plays:** runs, landings, counts, points, what was bought, keepsakes, album, endings, logros, the day's trips, the last hundred runs. In whatever order they played, with internet or without, nothing is lost and nothing counts twice.
- **Steam never touches the libreta itself.** The game puts a copy in a box that Steam carries, and when it opens it reads the box and joins the two. Whatever Steam does with the box, and whichever answer the player gives to its window, the libreta here is whole.
- **Each computer writes down what it has added.** That is what lets two libretas be joined without counting twice: the newest page of each computer, and the sum of all of them. Which computer it is, it knows from a name made by chance and kept outside the game's folder, so that a folder carried on a memory stick does not pass for the one it was copied from.
- **What cannot be added up is chosen by its date:** the last line, the cross, the raft's name, which keepsakes go along, the thing in the tin. The last change stands, wherever it was made.
- **The title says it once:** «Llegaron 8 viajes por Steam. Cruzaron más rápido que tú.»
- **Two libretas that never met are asked about.** Somebody who has played v1 on both computers gets one question: «Steam guarda una tuya con 14 viajes. La de aquí tiene 6, y no se conocen: las dos hablan mal de ti. Si las juntas, no se deshace. Si no, la de aquí no sube a Steam: eso se cambia en Ajustes.» «Juntarlas» or «Dejarlas aparte». (In the menus the *libreta* is the notebook of one run, so the player reads «bitácora», the heading that the list of past runs already has.)
- **The day's trip knows on which computer it is.** Left halfway on one, it cannot be started on the other nor closed by it: «Lo empezaste en otra computadora: allá lo sigues.» If two were played because the computers had not talked, one stands, and it is the one the friends see.
- **One box in Ajustes,** in the Steam copy alone: «Lo guardado aquí es de mi cuenta de Steam», for whoever answered too fast.
- **What stays at home:** the run left halfway, the settings, the player's own key, what they look like, and the part of a friend's run, which has that friend's name in it.
- **Solo:** all of it is for exactly 1 player, offline too. In a party each player has their own.
- **A copy with no Steam** plays as today. It writes down what this computer adds, and nothing else changes.

## Capabilities

### Modified Capabilities

- `core-services`: ADDED "What each computer gave", "Two libretas put together"; MODIFIED "The days in the profile" (of `lo-que-toca-hoy`).
- `store` (of `la-copia-de-steam`): ADDED "The libreta kept on Steam", "Two libretas that never met".
- `logros` (of `los-logros`): MODIFIED "Another account of the store" (of `logros-en-steam`).
- `ui-shell`: ADDED "The account in the settings", "A day begun on another computer".

## Impact

- New: `game/scripts/run/casas.gd` (what each computer gave), `game/scripts/run/this_computer.gd` (its name, outside the folder), `game/scripts/run/libreta_share.gd` (the join), `game/scripts/store/cloud_box.gd` (the box of a copy with no store: does nothing), `game/scripts/store/steam_cloud_box.gd`.
- Changed: `scripts/run/perfil.gd` and `perfil_merge.gd` (section `[casas]`, a save inside the file's turn), `scripts/run/run_save.gd`, `run_save_keeper.gd`, `guest_book.gd`, `recuerdos_keeper.gd` and `herencia.gd` (the skill a kept run set out with), `scripts/run/daily_ledger.gd` (of `lo-que-toca-hoy`), `scenes/shell/daily_screen.gd` and `month_grid.gd` (of `lo-que-toca-hoy` and `la-cola-de-hoy`), `scenes/ui/confirm_box.gd` (deaf at first, of `logros-en-steam`), `scenes/shell/game_shell.gd` (says which computer this is, in the first pull request; reads the box before the title, writes it after a run and on closing), `scenes/shell/title_screen.gd` (a question and a line), `scenes/shell/settings_screen.gd` (a box), `tests/helpers/fake_steam.gd`, `tools/build/check.py` (one folder more of its own), `tools/build/steam_names.json`, `tools/build/LEAME-STEAM.txt` (two sentences), `tools/text/en_menus.json` and `locale/en.po`.
- On Steam's site, by hand: how much room each player has, one switch left off, and publishing it (`docs/release/steam.md`).
- No network message, no change to a run.
- Documents: `docs/v2/steam.md`, `docs/release/faq.es.md` and `faq.en.md`, `docs/release/steam.md`, `docs/PLAYTEST.md`.
- About 2,700 lines: 1,200 of code, 1,400 of tests, 100 of documents (the trial of design's Context came to 760 of the first and 1,300 of the second without the shell, the box and the windows). Two pull requests: group 1, about 900 of them, and the rest.
