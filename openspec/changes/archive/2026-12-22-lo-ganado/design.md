## Context

The between-runs layer (`la-experiencia` to `la-bitacora`) works; what is missing is telling the player about it at the moment they choose whether to go again.

## Reference games

- Shattered Pixel Dungeon (`Badges.java`, `RankingsScene.java`, `WndRanking.java`): badges still locked are listed dimmed with their condition, and the rankings screen opens a past run. Borrowed: unread endings are listed with how they are reached. Rejected: a toast for each badge in the run; ours are told once, at the end.
- Brogue CE (`gameOver`, `victory` in `RogueMain.c`): one page with the result and what it was worth before anything else. Borrowed: what was won comes first.
- DCSS (`hiscore_line` in `hiscores.cc`): a finished run is one line that says how it ended. Borrowed: the log names the ending.
- Don't Starve Together (wiki "Experience", "Curio Cabinet"): the end screen shows what the run earned before the way back to the lobby. Borrowed: the earnings and the page to spend them stand between a run and the next one.

## Decisions

- **D1. An unread ending has a hint and no name.** The name would give away El Niño; the hint is a way to play a run. Hint and name live in the ending's own file, so a new ending needs no script.
- **D2. An ending is kept when its scene plays.** A player who died before the party landed has not read it.
- **D3. One thing to try, not a list.** The keepsake furthest along, with its count. With none begun, a closed keepsake that changes each run, then the unread endings, then nothing. Looks left to win are still never named (`pelos-ganados`).
- **D4. The page opens over the summary on the run's own profile object**, so nothing standing behind the summary can save an older copy over what was bought.
- **D5. The points go quiet once every boost is bought.** All five boosts cost 15 points, about three runs. What points should buy after that is a balance question and is listed for the difficulty chat.
