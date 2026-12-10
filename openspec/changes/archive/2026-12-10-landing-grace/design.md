# Design: landing-grace

## Decisions

- **D1. Count from the island's set-up, not from the raft touching sand.** The director is made when the island is set up for the party, which is the landing; it needs no new signal. A capture's restart makes a new director, so a party sent back an island gets the grace again, which it needs most.
- **D2. 150 s.** Half a night (a night is 300 s). Enough to climb two palms, mend once and light a fogatica (2 driftwood, 1 dry grass); short enough that a party landing at dusk still meets the raid that night.
- **D3. The longer of the two, not their sum.** A party that lands 100 s before nightfall has 50 s of grace left and its roll is 20 to 60 s: the raid comes about when it would have.
- **D4. The roll is still drawn.** The stream stays in step, so the same seed gives the same later nights.

## Measured (run bot, seeds 1 to 20, 2026-12-10)

| | careful solo | careful four | lone rusher |
| --- | --- | --- | --- |
| After el-respiro | 16 | 12 | 2 |
| With the landing grace | 17 | 14 | 1 |

Captures still end 6 of the 9 lost careful runs, later in the stay. What is left for another change: a raft that arrives at 0 on a reef, water for four, and what the bot does when a patrol and a raid come together.

## Reference games

`reference/` was not cloned in this cloud checkout, so no file is named. The idea is the common one of a safe moment on arrival: the roguelikes do not wake a level's monsters the turn the player takes the stairs. Don't Starve Together (wiki pages "Hound", "Hound Attack") warns before its periodic attacks and does not start one in the first days of a world; we take only the idea that a timed threat leaves a newcomer a quiet start.

## Risks

- A party that lands late in the night may see no raid that night. The nest still grows at dawn, so the next night's wave is larger.
