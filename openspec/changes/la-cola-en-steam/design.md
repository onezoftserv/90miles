## Context

- `la-cola-de-hoy` has the seam (`ScoreTable`, D1 to D3), what is sent and when (D4, D5), the try on another computer (D6) and the page. Reading Steam's side for this change mended six points there, before anything is built: an answer says whether the store could answer; looking makes no table; every result is sent only after asking; whose it is; today's first and not all at once; one that is settled is not asked about again.
- `la-copia-de-steam`: `SteamLink` starts Steam, runs its callbacks once a frame, and gives the account, the clock and the Steam name. It is the only one that does.
- `logros-en-steam` (D5) keeps in the profile which Steam accounts are its owner's (`store_accounts`) and which are not (`store_refused`), and asks once.
- The add-on's calls, with links and dates, and what nobody could check, are in the project files (`v2-specs/steam/facts/score-row.md`). In short, for GodotSteam 4.24:
  - `findLeaderboard(name)` and `findOrCreateLeaderboard(name, 2, 1)` (highest first, a number) answer with `leaderboard_find_result(handle, found)`. The signal does not say the name; `getLeaderboardName(handle)` does.
  - `uploadLeaderboardScore(score, keep_best, details, handle)` answers with `leaderboard_score_uploaded(success, handle, this_score)`. **`keep_best` is false when it is left out**, and then a worse result takes the place of a better one.
  - `downloadLeaderboardEntries(start, end, request, handle)`, `downloadLeaderboardEntriesForUsers(ids, handle)` answer with `leaderboard_scores_downloaded(message, handle, entries)`. The signal says the table and not the question. There is no yes or no in it.
  - `set_leaderboard_details_max(n)`: a row brings back as many numbers as were asked for, and not as many as were sent.
  - `getFriendPersonaName(id)` gives a name, "" or "[unknown]" while Steam does not have it; `requestUserInformation(id, true)` asks for it, and `persona_state_change` says that something of somebody's came; `getFriendRelationship(id)` says 5 or 6 for somebody the player has blocked. Its 1, which is called "blocked", is a friend request turned away ([`isteamfriends.h`](https://github.com/ValveSoftware/Proton/tree/proton_10.0/lsteamclient)).
  - An older version of the add-on (4.6, the only one whose source could be read) gives in the signal its own list, which it empties at the next answer, does not clear the numbers of one row before the next, and says that a call failed with another signal, `steamworks_error(failed_signal, message)`.
  - Steam's yes is 1, where Godot's is 0.
  - Valve: one upload at a time and 10 in 10 minutes, one question by users at a time, 10,000 tables a game, 64 numbers beside a result.
- Each account has one entry in each table. Steam has none for a party, so in a group each player sends their own.

## Goals / Non-Goals

**Goals:** the first result that reaches Steam stands, from however many computers; no answer is taken for another's; nobody's result under somebody else's name; a page that never waits.

**Non-Goals:** the world's list (`la-cola-de-hoy`, D8); proof that a result is honest: the game writes it and so can a cheat, and tables that only a server writes need a server of ours; deleting a false one from the game (it needs a key that never leaves the owner's hands); phones, which cannot write there.

## Decisions

- **D1. `SteamScores`** (`game/scripts/store/steam_scores.gd`) is the `ScoreTable` of the copy with the tag `steam`. It holds a `SteamLink` and calls nothing of Steam's but ten names: the six of tables above, `set_leaderboard_details_max`, and the three of people. `ready()`: the link is up and `connected()`; an answer that is late only makes the line wait (D3). `account()`: `steam:` and the first 12 letters of the SHA-256 of the account's number, the same sum that `logros-en-steam` keeps, and "" while the link has none: no sum is made of a 0.
- **D2. One line of questions.** Each has its kind, its table and who asked; only the head is out. The next signal answers the head when its handle and its kind are the head's; anything else is dropped. A find is checked by name (`getLeaderboardName`), so an old one never gives today's handle for yesterday's table. The rows are copied (`duplicate(true)`) as the signal comes, because the list may be the add-on's own. `steamworks_error`, if the pinned version has it, answers the head with "it could not say". Handles are kept by name for this launch and always passed: the add-on remembers "the last one" by itself, and that is somebody else's when two tables are open. What asks for the player's own entry goes to the front of the line, "Salir solo" first.
- **D3. An answer that never comes.** The caller has its no after 5 seconds, as the seam says. The line stays shut until the lost answer does come, or 30 seconds: a late, empty list of friends would otherwise be read as "I have no entry", and a second try would go up.
- **D4. "I have none" takes two answers.** A table that is not found, with `connected()` before and after, holds nothing of anybody's: that is "there is none", and nothing more is asked. In one that is there, `read_mine` asks by the account's number and, when the list comes empty, asks again for the one row around me and takes it only if it is mine. Only two empty lists, with `connected()` before and after, are "there is none" (`ok`, no rows). Anything else is "it could not say". The add-on's own guide tells of empty lists for no known reason.
- **D5. Sending.** The table is found or made **first**, then `read_mine` asks it, then `uploadLeaderboardScore(number, true, details, handle)`: always `true`. The 0 goes with an empty list. `success` 1 is settled, whether or not `score_changed` says that it changed: an equal or better one was there. The twelve numbers go as they are, and `set_leaderboard_details_max(12)` is asked once. The numbers of a row whose result is 0 are not looked at.
- **D6. Reading.** Friends: `downloadLeaderboardEntries(0, 0, 2, handle)`; my own row is added from `read_mine` and a second one with my number is dropped, because no page says whether Steam puts me among my friends. While my result waits, my row is the libreta's and not the 0 that is up there. Around me: from 3 above to 3 below; with no entry of mine there is none. A row whose `getFriendRelationship` is 5 or 6 is left out: people the player has blocked. A 1 is not one of them. Equal numbers stay in Steam's order.
- **D7. Names.** The friends' are known at once. For the others the name is asked for and looked at again each poll, and the whole answer waits up to 2 seconds for it; one that did not come is «Alguien» / "Somebody". Letters that the game cannot draw are dropped, and a name with fewer than 2 left is that word too; then the 24 letters of the seam. `tu-gente-en-steam` has the same rule for the friends' list: whoever is built first writes the function and the other one uses it. No name and no number of an account goes in the log.
- **D8. The clock** is the link's, when it is later than `Serie.SINCE`; otherwise -1 and the computer's counts, as in every copy.
- **D9. Whose, and until when** (`may_go`). The seam sends a result begun with no store account with whoever is in. Here the profile knows more: it goes only with an account that is in `store_accounts` (`logros-en-steam`, D5; the first account ever is put there before anything is sent), and while the title's question has no answer it waits. One begun with an account in goes with that one, whoever it is: they were the one playing. One of more than 7 days ago is settled without going: nobody looks at that table.
  - **The entry that is up there is asked about in the same way.** What the table holds ends a day here ("The try on another computer") only when the account in is in `store_accounts`. With a brother's, nothing is asked, his result does not become ours, and the trip starts.
- **D10. How many tables.** Two for each day that somebody plays, made by the first who sends. 10,000 are more than 13 years. Looking makes none, so a page opened on a day that nobody played costs nothing. No name for the public is given to them on Steam's site, so they are seen only from the game.

## References

- **Shattered Pixel Dungeon** (`WndDailies`, `Rankings.dailyScoreHistory`): the daily lives in the player's own file and no store has it. Borrowed: that half is whole by itself (`la-cola-de-hoy`), so this one may fail at any hour.
- **DCSS** (`hiscores.cc`, `hiscores_new_entry`): the result goes first in the game's own file; anything online comes after. Borrowed.
- **Brogue CE** (`platformdependent.c`, `getHighScoresList`): a list of this computer alone. Nothing to take for a store's.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): our notes name no table of results. Nothing to take.

## Risks / Trade-offs

- **[Keep the best may keep only the first]** One developer, with another engine, saw that until a setting of the counter on Steam's site was changed. By-hand case 1 goes before anything else: if it is so, the 0 would never give way to the result, and the 0 is not sent.
- **[An empty answer after our 0]** Then nothing goes (`la-cola-de-hoy`, D5) and the result waits for another start. If it happens often (case 5 counts it), the friends see «en camino» for longer.
- **[Two people, one libreta]** The day is the libreta's and not the person's: when one of them has gone, the other's page says that the day is spent. It is so in every copy of the game.
- **[A second try that ends first]** Two computers with no internet can each play the day. The first result that gets to Steam is the one that stands, there and in the libreta (`dos-casas-una-libreta`, D8), also if it began second.
- **[A cheat]** can write any number under their own account, and make tables. Friends see friends, and the page says that nobody checks. One false entry can be deleted by the owner, from outside the game.
- **[GodotSteam 5]** drops the dictionaries these signals carry. This class is the only one that reads them.
