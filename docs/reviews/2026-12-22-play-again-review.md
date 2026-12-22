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

1. **The easing no longer carries a novice to land.** With every level, keepsake and boost the novice won 14 of 20 on 2026-12-12 and 0 of 20 now. That is the player the Experiencia levels exist for. Why is in "The novice's fall" below.
2. **What is carried does not show in the wins.** The veteran, with every keepsake and boost and no easing, wins no more than a careful player with nothing.
3. **The points run out.** All five boosts cost 15 points, about three runs; after that nothing asks for them. The summary now goes quiet about them, but they need something to buy.
4. **A landing costs two levels.** After a first landing at level 2 the next run starts at level 0. It is the design's rule; with finding 1 it may bite harder than meant.

## The novice's fall, for whoever retunes

The run bot as a novice, alone, with everything carried at the top level (`--policies=novice --party=1 --meta`), seeds 1 to 20 on each commit. Four wins either way is noise. Logs: project files, `novice-drop-2026-12-22/`.

| Main at (UTC-5) | Wins | What came in since the row above |
| --- | --- | --- |
| 12-12 03:01, 13c42f3a | 13 | |
| 12-12 15:04, f2721ac1 | 14 | the rebalance, parajes, art |
| 12-12 19:23, 880933c0 | 9 | the reefs thin from the first one, 0.2 a stage |
| 12-13 02:54, ed24a13f | 11 | salvage; the levels tuned to this number (`sin-regalo`) |
| 12-13 04:15, 21a1b3bf | 5 | `el-norte`: a stay past 4 minutes stops the still and roughens the crossing out |
| 12-13 04:41, 7715a9bb | 5 | the compass and charts, no change |
| 12-13 05:02, 7c5183ee | 3 | `el-recorte`: 0.3 a stage |
| 12-13 16:33, 12c5e83d | 2 | forks, the lighthouse, urchins, sunburn, plants |
| 12-14 01:14, 39268ee4 | 1 | waterspout, sargassum, sea creatures |
| `las-noventa-millas`, 84caa0ff | 0 | island 6 is the bar the tide takes |
| 12-17, 5dfaa39c, and today | 0 | |

**Why nobody saw it.** `el-norte` and `el-recorte` were measured with careful players and with a novice carrying nothing, whose target is "at most 15%", so 0 of 20 passed. The novice with everything carried was not run again after the morning of 12-13. The two came in two hours after the levels were tuned to 11.

**What did it, checked on today's main** by undoing each cause (with the fixes below in):

| Undone | Wins |
| --- | --- |
| nothing | 0 |
| `el-norte` off | 1 |
| reefs thin 0.2 and not 0.3 | 1 |
| both | 0 |
| island 6 a reef and not the bar | 2 |
| all three | 6 |

So it is a real jump in difficulty, made of three steps that each close the way round the others. The old wins were won in one place: the novice washed up on island 6, and stayed 5 to 20 minutes on a reef with water, food and rope until a whole raft stood there. The norte punishes that stay, the thinner reef starves it, and the bar has no water at all and goes under in six minutes. The rest, from 6 to 11, is spread over islands 3 to 5 as they are now (the storm key, the wreck, the lighthouse).

**Where today's 20 die, and of what.** Nine on the final bar: five whose raft broke on the way in, three of thirst, one to the raid crabs. Four on the storm key, three of them by lightning. Four at the wreck (two drowned coming in, one of thirst, one to a land crab). Two on reefs, one at the lighthouse. In the seven runs traced step by step, the player often set out with 0 to 25 energy, so the crossing cost health as well, and came ashore thirsty.

**The last crossing alone is most of a raft.** From island 6 it is 150 s and 18 to 20 beats, and took 65 to 73 off the raft on average when the novice could still reach it (about 30 on the first crossing). By those averages a raft that sets out under about 75 does not arrive.

**Bugs, fixed (`la-soga-del-banco`).** A raft that the landing wore to 0 on the final bar left 1 rope of the 3 it takes, and the bar has no other: that run was lost whatever the player did, a real player's too. A raft that arrives there under 30 cannot be mended either, but the last tide carries it off loose, as designed.

**Faults of the bot, fixed.** They cost runs, but not the drop: with them fixed the novice still wins 0.
- It never ran the last tide's clock, so the bar stood dry for good and a loose raft never floated off.
- It stepped toward ground it wanted to see and back from what stood there, five minutes long, until thirst.
- It took a block of 10 cells for seen after crossing its corner, and stood half an hour near the inner tube it lacked.

With the same fixes the careful solo player wins 13 of 20 (12 before) and the novice with nothing 0 of 20.

**Ways to retune, not tried.** The levels raise the islands' stock (`experiencia_tuning.tres`, `island_share_per_level`) but the share is taken of what the thinning left, and nothing in them touches the norte: either could change; or the bar could hold one drink; or the target for this player could be written down, so the next change is measured against it. The last costs nothing and would have caught this.
