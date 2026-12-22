## Why

A run that opens Grandpa's knife, a hat and a new oficio tells the player so in three lines of small print, all alike, under the whole party's fates; with four players it is under the frame. The line gives a keepsake's name and not what it does, and "Otra vez" sets out without it unless the player first opens Recuerdos and picks it. In eight runs played in a row by a player who only presses "Otra vez", none of the four keepsakes won ever came along.

Some of what the run wins is wrong or never said: killing a shark opens the knife one run late, while that night's summary tells the player to go and kill a shark; plants learned for good, first visits to an island and new people pass in silence; and "Con 2 · Nav 2" is repeated word for word, run after run, when nothing rose.

## What Changes

- The summary reads from the player outwards: their own row, "Lo que ganaste", "Para el próximo viaje", the other players, the libreta.
- "Lo que ganaste" shows each thing won as a prize: its picture, its name and what it is good for, one after another with a chime. New endings, oficios, keepsakes, hairs and hats, plants and recipes kept for good, islands and people met for the first time. A run that won nothing has no such heading.
- A keepsake just won goes in the bag for the next run by itself while one of the two places is free. The player can still change it on the Recuerdos page.
- The run's kills are counted before the keepsakes open, so the knife opens the night the shark dies. The tiger shark and the hammerhead, which can be killed now, count as sharks.
- The skills line only speaks when the run raised one, in whole words. Back from the Recuerdos page, the summary says the points that are left. The album's total says how many kinds are new.

## Impact

- Specs: `endings-progression`, `ui-shell`.
- Code: `run_prize.gd` and `prize_row.gd` (new), `summary_screen.gd`, `run_summary.gd`, `recuerdos_keeper.gd`, `libreta_keeper.gd`, `album_keeper.gd`, `finales.gd`, `herencia.gd`; data: `el_tigre.tres`, `cornuda.tres`. No difficulty number changes.
