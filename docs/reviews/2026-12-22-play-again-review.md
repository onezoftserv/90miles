# Play-again review, 2026-12-22

Measured on 99d53406. The question: why start another run? Method: ten runs in a row on one profile in the running game, with every end-of-run screen and Recuerdos page photographed; the 168-island census of the whole-run review read run by run; and 100 run-bot runs against the difficulty targets. The runs in a row were ended by script, so they show the screens and not the play between them.

## What each run shows for the first time

Kinds of islands, creatures, people, set pieces and ways off, in twelve seeds played in order.

| Run | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| New to this player | 76 | 22 | 3 | 6 | 11 | 9 | 1 | 0 | 1 | 4 | 0 | 0 |

The islands carry the first six runs well. After that a run is new only through what the player sets out to do, so the game has to say what there is to do. It did not.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | There are six endings and the game never names, counts or hints at one. Whoever lands alone sees *Solo* and has no sign that anything else exists | `lo-ganado` |
| 2 | After a landing, everything won is below the libreta the card has just read back, out of the frame, and neither a keyboard nor a gamepad can scroll to it | `lo-ganado` |
| 3 | "Gástalos en Recuerdos" stands beside "Otra vez", which starts a run without passing by Recuerdos. A player who keeps pressing "Otra vez" never spends a point nor brings a keepsake | `lo-ganado` |
| 4 | The first landing opens the hard background and nothing says so | `lo-ganado` |
| 5 | Nothing says what is close: not that two raft crossings of three are done, nor what to try next | `lo-ganado` |
| 6 | With 12 points banked the points line disappears without a word | `lo-ganado` |
| 7 | Nobody remembers you. Ramón, Caridad and the rest meet a player's tenth run as they met the first, though the design says they greet you with "¿Tú otra vez?" | `te-conozco` |
| 8 | The libreta repeats itself: each stop has four lines drawn blind, and in ten runs one island's line came up three times | `te-conozco` |

### Left as it is

- The hairs and hats left to win are still not named: that is a decision of `pelos-ganados`.
- The challenges, the daily run and the seeded run are v2 by the owner's decision of 2026-11-08.

## Difficulty and prices, for the Duet chat

Nothing here was tuned. Run bot, seeds 1 to 20, logs in the project files (`play-again-2026-12-22/`).

| Player | Won | Target | Median island | What ends the others |
| --- | --- | --- | --- | --- |
| Careful, solo, nothing carried | 12 of 20 | 35 to 55% | 6 | thirst 4, drowning 3, hammerhead 1 |
| Careful, four players | 10 of 20 | 35 to 55% | 6 | thirst 4, hunger 3, others 3 |
| Veteran, solo (`--meta=0`) | 9 of 20 | at most 65% | 6 | thirst 8, drowning 2, hunger 1 |
| Novice, solo, nothing carried | 0 of 20 | at most 15% | 3.5 | thirst 12, drowning 7, lightning 1 |
| Novice, solo, everything carried at the top level (`--meta`) | 0 of 20 | none written | 6 | drowning 8, thirst 6, animals 4, lightning 2 |

Four wins either way is noise at this size, so careful solo at 60% is inside the band's error.

1. **The easing no longer carries a novice to land.** With every level, keepsake and boost the novice won 7 to 10 of 20 on 2026-12-12 and 0 of 20 now. It gets three islands further and stops there. That is the player the Experiencia levels exist for.
2. **What is carried does not show in the wins.** The veteran, with every keepsake and boost and no easing, wins no more than a careful player with nothing.
3. **The points run out.** All five boosts cost 15 points, about three runs; after that nothing asks for them. The summary now goes quiet about them, but they need something to buy.
4. **A landing costs two levels.** After a first landing at level 2 the next run starts at level 0. It is the design's rule; with finding 1 it may bite harder than meant.
