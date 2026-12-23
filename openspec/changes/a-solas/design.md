# Design: a-solas

## What the check found

Counted with the run bot on main ee8fd86d (2026-12-23), then before and after on cde0d3c7. The careful player alone wins about nine runs in ten; four careful players, the veteran and the novice who carries everything are inside their targets or within noise of an edge, and the novice with nothing never lands. So one player needs a change, and the change should reach the others as little as it can.

Two things about that player's runs:

- They reach the late reefs with water to spare. The lowest thirst of a stay is about 35 on the first two islands and 60 to 75 on the next three.
- They travel by night, when thirst ran at half. A stay on a late reef is two to five minutes of the dark.

## Decisions

- **D1. Thirst, by night most of all.** Tried on ee8fd86d, careful and alone, seeds from 1:

| Setting | Wins |
| --- | --- |
| as it is | 24 of 27 |
| landing wear half as much again, or two and three times the wear a stage adds | 13 of 14, 14 of 15, 14 of 15 |
| hardly any coconut or seep left from island 3 on | 17 of 19 |
| 6 coconuts on the sandbar, not 7 | 8 of 9 |
| thirst ×1.15; ×1.3 | 8 of 9; 13 of 14 |
| thirst ×1.4; ×1.5 | 13 of 23; 7 of 14, and most of them die on the first two or three islands |
| thirst ×1.5 with 10 coconuts on the sandbar | 15 of 22 |
| the night at ×1, thirst as it is | 15 of 19 |
| thirst ×1.2, the night at ×0.75 | 26 of 36 |
| **thirst ×1.2, the night at ×1** | **21 of 40** |

  The raft and the stock hardly touch this player. Thirst alone does nothing until it empties the first day, and then it ends the run on the beach where it began, which teaches nobody anything. With the night dearer the losses fall on islands 3 to 6.
- **D2. Only alone.** The same thirst for everybody took four careful players from 16 of 27 to 4 of 20, even with 40% more coconuts a head: a party's losses are long stays, after a raid or with somebody taken, and no stock feeds four people through a day of waiting. So the rule is for a run with nobody else in it. It has a reason a player can feel: nobody shares the work, the shade or the watch.
- **D3. Nobody else in the run, alive or dead.** The game's older "solo" (`SurvivalMeters.solo`) is "nobody else alive", and would make the last one left of a party thirstier as their friends die. A party changes in nothing, run for run.
- **D4. The veteran is left alone.** They win no more with this than before, and sit just under their limit.
- **D5. The sea's help weighs more.** The novice who carries everything also plays alone: with this thirst they landed 8 of 25. At 5% a level (×0.66 at level 8, it was ×0.78) they are back where they were. It eases hunger too, and a party whose host has levels; nobody measures that party.
- **D6. No new words.** The thirst row's arrow is drawn from what the bar does, so by night it now shows one arrow alone and none in a party. `MeterWhy` stays silent at the pace of the place and the hour.

## Three rules the check was asked to judge

RULES_TODO

## Sleeping by a fire

SLEEP_TODO

## Reference games

- **Don't Starve Together** (wiki: *Hunger*; `docs/REFERENCE_DST.md`): the meters run at one pace however many play, and a server's owner may change it. Rejected: our two targets, alone and in four, cannot both be met with one pace.
- **Shattered Pixel Dungeon** (`Hunger.java`), **Brogue CE** (`playerTurnEnded` in `Time.c`), **DCSS** (no hunger any more; the Zot clock presses instead): one player only, so nothing to borrow on parties. Borrowed from all three: the pressure is on time spent, not on a stock that runs out by itself.

From our earlier changes' notes and from memory; their sources were not read again for this one.

## Measured

Main cde0d3c7 with and without this change, the run bot, seeds from 1.

MEASURED_TODO
