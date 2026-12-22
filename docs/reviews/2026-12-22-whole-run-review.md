# Whole-run review, 2026-12-22

Measured on f29beef5, after the fog, the crocodile, the patrol plane, the NPC balseros, the small characters and the freighter. The last review looked at single systems; this one looks at runs from island 1 to the last crossing. Method: 104 run-bot runs timed per island, a census of what stands on 168 islands (28 runs), and the American cutter's capture played through in the running game. A bot does not get bored and does not look around, so "nothing to decide" below means what it measures: time with the raft ready and nothing left to gather or build.

## How long an island lasts

Medians in seconds.

| Player | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | --- | --- | --- | --- | --- | --- |
| Careful, solo (68 runs) | 565 | 502 | 82 | 78 | 408 | 164 |
| Careful, four players (12) | 423 | 645 | 114 | 455 | 605 | 72 |
| Veteran, solo (12) | 435 | 79 | 134 | 263 | 363 | 135 |

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | 36% of a careful solo run is spent beside a raft that is ready. Island 2 is the worst: about 6 minutes at a time, because a boat sees every launch by day, and nothing lets the time pass | `la-espera` |
| 2 | Caught at sea by the American cutter, the scene shows the island you left, with the Cuban patrol boat sweeping it | `en-alta-mar` |
| 3 | The thirst or hunger bubble covers the cutter's warning, the one line that says how to escape | `en-alta-mar` |
| 4 | The patrol plane comes 60 to 120 s after landing, on islands a careful player leaves in about 80 s: it often meets nobody | `en-alta-mar` |
| 5 | The libreta's page stays over the sea while the cutter closes in | `en-alta-mar` |
| 6 | Islands 3 and 4 hold the most people and set pieces of the run and get the shortest stays: 69% and 54% of them are under 2 minutes. Walking past every named place takes about 30 s, so it is not the norte's clock that hurries the player: nothing there is needed | `el-humito` |
| 7 | Island 1 has nobody on it in 9 runs of 28, island 2 in 5: the longest stays of the run are the emptiest | left as it is |

### Why leave the beach

From island 3 the raft arrives at a median 58 of 100 and leaves at 100, and the last nail goes in 26 s after landing. The wood washes up where the raft does. After that a player who has water has no reason to go inland, and the run's points pay one per island reached and nothing for what was seen on it. That is a question of prices, so the numbers are in the list below; the part that is not a number (nothing on the screen said that somebody was on the island) is `el-humito`: their smoke shows at the edge of the view.

### Nobody on island 1 or 2

Left as it is. Who stands there is a roll, and holding the roll would put the same woman on the first beach every run. The first island is also where the raft is learned. With `la-espera` the empty hours of island 2 no longer have to be sat through.

## What works

- The crossings have to be played. A bot that does nothing at sea wins 0 of 16; one that plays wins 11 of 16.
- The American capture works from the chase to the return: the scene, both officers, the island before, thirst and hunger raised, the bag kept.
- Fog and squalls open a daytime launch, so the weather is worth watching on island 2.
- Plane and crocodile do not move the win rate: 7 of 10 with and without the plane, 6 of 10 with and without the crocodile's fog hunt.
- An idle raft is caught by the cutter: 7 of 7 when it was logged. An earlier note of rafts slipping past it was not reproduced.

## Difficulty and prices, for the Duet chat

Not tuned here.

1. **The raft is always the right way off.** Mending from 58 to 100 costs about 26 s and beach wood, so a worn raft never pushes a player to one of the other routes.
2. **Being seen by the plane is always worth it for a player who knows.** The box pays water and rations; its price is the American cutter, and tying down beats either cutter at no cost.
3. **Choices priced in time are free on island 2.** The queue (150 s) and the wedding (360 s) cost minutes the player had to wait anyway. `la-espera` gives those minutes some worth in real time, not in the game's.
4. **Exploring pays nothing between runs.** One point per island reached, and Experiencia by win or loss only.
5. **Island 5 waits too.** The median wait beside a ready raft is 110 s there, up to 642.
