# Design: el-respiro

## Measured (run bot, seeds 1 to 20, 2026-12-10)

| | careful solo | careful four | lone rusher |
| --- | --- | --- | --- |
| Before the waves (tuning-pass-1) | 20 | 17 | 5 |
| After wave 3, bot unchanged | 14 | 9 | 1 |
| The breather on land, bot stands still when empty | 15 | 11 | 2 |
| The breather also afloat | 16 | 11 | 2 |
| With the bot's three mistakes fixed (shipped) | 16 | 12 | 2 |

Older commits, careful solo, seeds 1 to 10: 10 wins before wave 1 (f4256ea), 7 after wave 1 (ae01c85), 7 after wave 2 (5ccf7e8), 5 after wave 3.

What the traces showed:

1. Energy is 0 from the first raft on, in the old code too. The old runs won because nothing asked for legs at the wrong time.
2. Since squall-pressure the bot leaves island 1 at about the same second in every run and lands on the coast cay at night, into the crab raid. It flees to the shallows, a patrol finds it there, and the capture sends it back to island 1 with no raft and no energy.
3. On the later reefs a raft that arrives at 0 has to be built again, at a crawl, while thirst runs.

## Decisions

- **D1. A breather, not cheaper work or richer meals.** Making the raft cheaper or a meal worth more moves every number in the run-bot table and still leaves a player with no food no move. A floor only changes the empty case.
- **D2. Cap 25.** It is the bot's own "fetch a meal" line and above the 15 a wade needs. Under it a raft stage (30 energy) still cannot be done in one go, so food, the siesta (+36) and the night (+50) keep their worth.
- **D3. 5 s of wait, 0.5 a second.** A whole breather is 55 s; the siesta gives 0.4 a second but to 100 and only at midday in shade. Standing still costs the thirst of that minute (about 6 by day), which is the price.
- **D4. Afloat counts.** With no energy a body in water only drifts, so a land-only rule left the worst case as it was. Floating with hands off is rest; swimming is not.
- **D5. Not on a crossing.** The sea stays tense: at sea the crew's energy is what it brought.
- **D6. "Hands off" is the intent, not the velocity.** A floating body moves with the current and still rests; a player pushing against a wall does not.
- **D7. No new HUD element.** The energy bar already shows it; the one hint a player meets when empty now names it. A breather mark over the head is left for after a playtest.
- **D8. Not for a captive.** A captive is carried or sits in the dinghy; what they have left when they are let go is part of the capture's price.

## The bot

- Stands still for the breather (to 20) when it has no energy and no food in hand, before any other errand, and drops an errand that ran it dry on the way.
- A target it cannot reach only for want of the energy to wade is no longer marked bad for the rest of the island: it takes the breather and tries again.
- Standing in water with no dry way out, it wades out instead of waiting for ever.
- At a build site it no longer lets go every second to fetch a drink that cannot be had.

## Reference games

`reference/` is git-ignored and was not cloned in this cloud checkout, so no file was read for this change and none is named. The idea borrowed is the one all three roguelikes share and that we noted in earlier changes: a turn spent resting in place gives a little back (Brogue's rest and search turns, DCSS's rest command, Shattered Pixel Dungeon's wait). Rejected from them: resting to full. Ours stops at a quarter so food still matters. Don't Starve Together has no energy meter, so nothing is taken from it; its nearest rule (wiki pages "Sleep", "Tent", "Siesta Lean-to") is already our siesta and night sleep in rest-and-sleep.

## What is left (not in this change)

1. **Capture on the coast cay.** 7 of the 12 losses still follow a capture in the first night there (stays of 900 to 2,000 s, then thirst). Either the night raid should not start within a minute of a landing, or the bot should not hide in the shallows by a patrol's lane. Needs a decision and its own change.
2. **A raft that arrives at 0 on a reef** (5 losses): the rebuild at a crawl outlasts the water. The breather helps; the bot does not yet breathe before a raft stage.
3. **Water for four.** A party of four is under 50 thirst on 4 of 6 islands even in the runs it wins.
4. The lone rusher wins 2 of 20; before the waves 5.

## Risks

- A player can now always stand up from 0. Crawling becomes a state one chooses to stay in; the exhausted crawl tests are unchanged because they spend energy or move.
- Any test that leaves a body idle for more than 5 s with energy under 25 now sees energy rise. The full suite decides.
