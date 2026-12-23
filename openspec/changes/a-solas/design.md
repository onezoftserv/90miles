# Design: a-solas

## What the check found

Tried out with the run bot on main ee8fd86d (2026-12-23), then counted before and after on cde0d3c7, which has the last of the open pull requests in (the raft that keeps crabs and dogs off among them). Before, on cde0d3c7: careful alone 32 of 40, four careful players 42 of 59, the veteran 37 of 40, all over their targets; the novice who carries everything 21 of 40, inside; the novice with nothing 1 of 20, inside.

What the three have in common:

- They reach the late reefs with water to spare. Alone and careful, the lowest thirst of a stay is about 35 on the first two islands and 60 to 75 on the next three.
- They travel by night, when thirst ran at half. A stay on a late reef is often two to five minutes of the dark.

## Decisions

- **D1. The night, for everybody.** Four careful players on cde0d3c7, by what the night multiplies thirst by:

| ×0.5 (before) | ×0.6 | ×0.7 | ×0.8 | **×0.9** | ×1 |
| --- | --- | --- | --- | --- | --- |
| 42 of 59 | 19 of 35 | 12 of 18 | 23 of 39 | 31 of 57 | 7 of 25 |

- **D2. Alone, a fifth thirstier too.** Careful and alone on ee8fd86d, seeds from 1:

| Setting | Wins |
| --- | --- |
| as it was | 25 of 28 |
| landing wear half as much again, or two and three times the wear a stage adds | 15 of 16 each |
| hardly any coconut or seep left from island 3 on | 17 of 20 |
| 6 coconuts on the sandbar, not 7 | 7 of 8 |
| thirst ×1.15; ×1.3 | 8 of 9; 15 of 16 |
| thirst ×1.4; ×1.5 | 13 of 24; 8 of 16, and most of the losses are on the first three islands |
| thirst ×1.5 with 10 coconuts on the sandbar | 15 of 23 |
| the night at ×1, thirst as it was | 15 of 20 |
| thirst ×1.2, the night at ×0.75 | 27 of 37 |
| **thirst ×1.2, the night at ×1** | **21 of 40** |

  The raft and the stock hardly touch this player. Thirst by itself does nothing until it empties the first day, and then it ends the run on the beach where it began, which teaches nobody anything. With the night dearer most losses fall on islands 3 to 6. ×1.25 was tried on cde0d3c7 and rejected: 14 of 35, seven of the losses dead on the first beach.
- **D3. Not the same for a party.** The lone player's thirst took four careful players on ee8fd86d from 17 of 28 to 4 of 20, even with 40% more coconuts a head: a party's losses are long stays, after a raid or with somebody taken, and no stock feeds four people through a day of waiting. The difference has a reason a player can feel: alone, nobody shares the work, the shade or the watch.
- **D4. Alone is nobody else in the run, alive or dead.** The game's older "solo" (`SurvivalMeters.solo`) is "nobody else alive", and would make the last one left of a party thirstier as their friends die.
- **D5. The veteran still reads high** (43 of 59, at most 65%; it was 37 of 40), within noise of the edge. More thirst does not touch them (25 of 35 at ×1.25). What does it is the early start: the boosts alone (15 of 17) or the carried skill alone (14 of 17) put them at sea at the first nightfall, and the second day finds them an island further on. Lowering it means taking back something a player earned, which is the owner's call.
- **D6. The sea's help weighs more.** The novice who carries everything also plays alone: with this thirst they landed 8 of 26 on ee8fd86d at the old 3% a level. At 4% (×0.72 at level 8, it was ×0.78) they land 26 of 60; 5% gave 27 of 43, over their target. It eases hunger too, and a party whose host has levels; nobody measures that party.
- **D7. No new words.** The thirst row's arrow is drawn from what the bar does, so by night it now shows one arrow. `MeterWhy` stays silent at the pace of the place and the hour.

## Three rules the check was asked to judge

- **Health mends only with hunger and thirst both at 50 or more: keep it.** With both at 30 the careful player alone lands 16 of 30, the same as with 50, and the novice who carries everything 8 of 17 against 13 of 30. It decides nobody's run, so the clearer number stays: half a bar.
- **Standing still in the sea costs what swimming does: keep it.** It is there so that deep water is never a place to wait, and a floating body already gets its breath back. The bot never floats to rest, so this is a judgement and not a count.
- **Nobody lies down between 15:00 and 20:00: keep it.** Waiting for the dark by a ready raft already covers those hours in the shade. The bot rests only when hurt, so it cannot count this either; the next section says why it matters little.

## Sleeping by a fire

The bot lies down only to mend a hurt, so no count here shows a player who sleeps for their energy, and it was not taught to. What was measured is the most that sleep could give: the careful player alone with energy that comes back ten times faster, standing anywhere, up to a full bar. They land 19 of 30, against 16 of 30 on the same seeds. Energy is not what ends these runs, thirst is, so a player who sleeps well should land a little more often and not much more.

## Reference games

- **Don't Starve Together** (wiki: *Hunger*; `docs/REFERENCE_DST.md`): the meters run at one pace however many play, and a server's owner may change it. Rejected: our two targets, alone and in four, cannot both be met with one pace.
- **Shattered Pixel Dungeon** (`Hunger.java`), **Brogue CE** (`playerTurnEnded` in `Time.c`), **DCSS** (no hunger any more; the Zot clock presses instead): one player only, so nothing to borrow on parties. Borrowed from all three: the pressure is on time spent, not on a stock that runs out by itself.

From our earlier changes' notes and from memory; their sources were not read again for this one.

## Measured

Main cde0d3c7 with and without this change, the run bot, seeds from 1.

| Party | Target | Before | After |
| --- | --- | --- | --- |
| Careful, alone (`attentive --sight=11`) | 35 to 55% | 32 of 40 (80%) | 31 of 59 (53%) |
| Careful, four players | 35 to 55% | 42 of 59 (71%) | 31 of 57 (54%) |
| Veteran, alone (`--meta=0`) | at most 65% | 37 of 40 (92%) | 43 of 59 (73%) |
| Novice, alone, nothing carried | at most 15% | 1 of 20 (5%) | 1 of 20 (5%) |
| Novice, alone, everything carried (`--meta`) | 35 to 55% | 21 of 40 (52%) | 26 of 60 (43%) |

- Seven points either way is what chance gives a count of 57 to 60. Both careful rows sit near the top of their band.
- The after rows of four and of the carried novice were counted with `--set` on this branch, with the numbers that ship.
- The careful player alone still loses to thirst first (21 of 28 losses); three of the 59 runs ended on the first beach.
