> v2. Change 9 of `docs/v2/steam.md`, the last one of that plan. Needs `la-copia-de-steam` (who starts Steam) and `logros-en-steam` (whose the libreta is); it changes two sentences of `lo-que-toca-hoy`. The part inside the profile (group 1) can be built before the others and is worth having in the first v2 that goes out. Written on 2026-12-23 against main at `95a8384c8`; check the file names again before starting.

## Why

Whoever plays on Steam and has two computers expects their game on both. Steam can carry a file from one to the other, and that is the danger: it carries it **over** the one that is there. Our libreta is a list of what happened and a pile of counts. Put one over the other and what was played on the sofa is gone, with no line anywhere to say so. Add them up and the first ten runs count twice.

And two computers that have not talked are no rare case. One evening without internet is enough, or a laptop shut before Steam had finished.

## What Changes

- **One libreta, on every computer where the player's Steam account plays:** runs, landings, counts, points, what was bought, keepsakes, album, endings, logros, the day's trips, the last hundred runs. In whatever order they played, with internet or without, nothing is lost and nothing counts twice.
- **Steam never touches the libreta itself.** The game puts a copy in a box that Steam carries, and when it opens it reads the box and joins the two. Whatever Steam does with the box, and whichever answer the player gives to its window, the libreta here is whole.
- **Each computer writes down what it has added.** That is what lets two libretas be joined without counting twice: the newest page of each computer, and the sum of all of them.
- **What cannot be added up is chosen by its date:** the last line, the cross, the raft's name, which keepsakes go along, the thing in the tin. The last change stands, wherever it was made.
- **The title says it once:** «Llegaron 8 viajes de tu otra computadora. Cruzaron más rápido que tú.»
- **Two libretas that never met are asked about.** Somebody who has played v1 on both computers gets one question: «Steam guarda otra libreta tuya, con 14 viajes. La de aquí tiene 6, y no se conocen. Las dos hablan mal de ti.» «Juntarlas» or «Dejarlas aparte».
- **The day's trip knows on which computer it is.** Left halfway on one, it cannot be started on the other nor closed by it: «Lo empezaste en otra computadora: allá lo sigues.»
- **One box in Ajustes,** in the Steam copy alone: «Esta libreta es de mi cuenta de Steam», for whoever answered too fast.
- **What stays at home:** the run left halfway, the settings, the player's own key, what they look like, and the part of a friend's run, which has that friend's name in it.
- **Solo:** all of it is for exactly 1 player, offline too. In a party each player has their own.
- **A copy with no Steam** plays as today. It writes down what this computer adds, and nothing else changes.

## Capabilities

### Modified Capabilities

- `core-services`: ADDED "What each computer gave", "Two libretas put together"; MODIFIED "The days in the profile" (of `lo-que-toca-hoy`).
- `store` (of `la-copia-de-steam`): ADDED "The libreta kept on Steam", "Two libretas that never met".
- `logros` (of `los-logros`): MODIFIED "Another account of the store" (of `logros-en-steam`).
- `ui-shell`: ADDED "The libreta in the settings".

## Impact

- New: `game/scripts/run/casas.gd` (what each computer gave), `game/scripts/run/libreta_share.gd` (the join), `game/scripts/store/cloud_box.gd` (the box of a copy with no store: does nothing), `game/scripts/store/steam_cloud_box.gd`.
- Changed: `scripts/run/perfil.gd` and `perfil_merge.gd` (section `[casas]`), `scripts/run/daily_ledger.gd` (of `lo-que-toca-hoy`), `scenes/shell/game_shell.gd` (reads the box before the title, writes it after a run and on closing), `scenes/shell/title_screen.gd` (a question and a line), `scenes/shell/settings_screen.gd` (a box), `tests/helpers/fake_steam.gd`, `tools/build/steam_names.json`.
- On Steam's site, by hand: how much room each player has, and one switch left off (`docs/release/steam.md`).
- No network message, no change to a run.
- Documents: `docs/v2/steam.md`, `docs/release/faq.es.md` and `faq.en.md`, `docs/release/steam.md`, `docs/PLAYTEST.md`.
- About 720 lines: 340 of code, 340 of tests, 40 of documents. Two pull requests: group 1, and the rest.
