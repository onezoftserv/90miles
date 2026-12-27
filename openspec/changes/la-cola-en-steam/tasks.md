## 1. Before starting

- [ ] 1.1 In the source of the add-on at the pinned version (`la-copia-de-steam`, 1.2): what `message` and the handle say when a download fails and when it is only empty; whether a find or an upload that fails sends its signal; whether a second call of one kind throws away the first; the keys of `this_score`; how many numbers `details` brings and whether one row's stay in the next; whether the list in the signal is emptied later; `steamworks_error`; the arguments of `persona_state_change`; the numbers of `getFriendRelationship`. Mend design D3 and D4 with it if the answer allows less.
- [ ] 1.2 With the account and the test number of the game, by-hand case 1 below: a 0, then a result, then a better one, then a worse one. If the best does not stay, the 0 is not sent (design, Risks), and that is said in `la-cola-de-hoy` before going on.

## 2. The class

- [ ] 2.1 `SteamScores` (design D1 to D8) and its line of questions as an object of its own with no Steam in it, so that its rules are tried alone.
- [ ] 2.2 The function that cleans a name, or `tu-gente-en-steam`'s if it is there; «Alguien» in `en_menus.json`, `build_po.py`.
- [ ] 2.3 `may_go` and `ours`: whose a result is, the 7 days, and that what the table holds ends a day only for the owner's account (design D9), with `whose` given by the shell.
- [ ] 2.4 `GameShell.score_table` picks it by feature tag, and only in the game itself.
- [ ] 2.5 In `steam_names.json`, with their arguments: the ten calls of design D1 and the signals it listens to (`leaderboard_find_result`, `leaderboard_score_uploaded`, `leaderboard_scores_downloaded`, `persona_state_change`, and `steamworks_error` if 1.1 finds it).
- [ ] 2.6 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `fake_steam.gd` learns tables that really keep the best or the last, the three signals with 2, 3 and 3 arguments, answers held back until the test lets them go, in the order the test says, `steamworks_error`, as many numbers as were asked for, a list that it uses again, and the three names of people.
- [ ] 3.2 `test_steam_scores_solo.gd` (exactly 1 player): 0 and then the result, one entry with its twelve; a worse one after a better one, settled; two finds asked together; my entry and the friends' asked together; a friends' answer late and empty; an empty answer by number and my row around me; both empty after our 0; an upload that fails, one that never answers, and the next start; twelve waiting; a table that nobody has made, looked at and then sent to; a row whose result is 0 with numbers of another; my row while my result waits; an account that is not known yet; no line; the clock at 0, before the series, dropped in the middle.
- [ ] 3.3 `test_steam_scores_whose.gd`: another account, the first one back, a trip with nobody in and each answer to the question, one with the question of the two libretas standing, one 8 days old; a brother's entry in the table of a day that is not played here; her result waiting and his account in, and she is not in his line.
- [ ] 3.4 Names: "[unknown]" that comes in 1 second, one that never comes, markup, 300 letters, none that can be drawn; me in the friends' list and me not in it; a relationship of 5, one of 6 and one of 1, and only the last is shown.
- [ ] 3.5 `test_lo_que_toca_al_grupo_net.gd`: host and two guests with a pretend Steam each.
- [ ] 3.6 A copy without the add-on: no call and no line in the log. The run bot and the recordings reach none.
- [ ] 3.7 Import, smoke and GUT pass.

## 4. By hand, with an account, and documents

- [ ] 4.1 One account: (1) as in 1.2, details too; (2) Steam in offline mode, what each question answers and how fast; (3) the clock at the start, offline and with the computer a day off; (4) the line cut between the end of a trip and the sending; (5) my entry read right after sending it, twenty times: how often is it empty; (6) around me with no entry of mine.
- [ ] 4.2 Two accounts or two computers: (7) am I among my friends' rows, and does a blocked one show; (8) a 0 on one computer and the page on the other; (9) two accounts on one computer, one with a result waiting; (10) an account that has spent nothing.
- [ ] 4.3 `docs/v2/steam.md` (change 7 built, "Score tables"), `tasks/la-cola-en-steam.md`.
- [ ] 4.4 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
