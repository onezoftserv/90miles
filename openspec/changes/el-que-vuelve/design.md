# Design: el-que-vuelve

## What was decided
The owner chose on 2026-12-22, from three options, "Back once, at the next island": once a run, a dead friend lands with the others on the next island, weak and with an empty bag. This replaces watching until the run ends (2026-11-08, `dead-spectate`). The rest below is ours.

## Reference games
| Game | How the dead return | Taken | Left |
| --- | --- | --- | --- |
| Shattered Pixel Dungeon (`Ankh`, `Hero.die`, `WndResurrect`) | an ankh found on the way brings the hero back once, with little of what they carried unless it was blessed | the price is the bag, and memories stay | an item to find: a friend's evening should not hang on a find |
| Brogue CE (`resurrectAlly` in `Monsters.c`) | the hero's death is final, but a dead ally can be brought back at an altar further on | the living reach a place and the friend is there again | a choice of who |
| DCSS (`ouch.cc`: `you.lives`) | a felid has few lives, and loses one each death | a count that everybody can read before they risk it | winning more of them |
| Don't Starve Together (wiki: Ghost Characters, Touch Stone/DST, Florid Postern; `docs/REFERENCE_DST.md`) | a ghost is brought back by the living, or at a stone that serves each player once, with partial meters and their things left where they died | once for each player, partial meters, things left behind | bringing back as often as one likes, a lower maximum of health |

## Decisions
**D1. At the landing, not before.** The host brings the dead back in the step that sends the party on (`IslandTravel.travel`, or a release after a capture that lands on a later island). So they count as living in everything a landing does: how much the island holds, what the raft asks, the save. A restart on the previous island brings nobody: it is no next island, and a party could be captured on purpose.

**D2. What weak means.** 30 health, what a revived player stands up with, and 50 of thirst, hunger, energy and morale (`party_tuning.tres`: `return_health`, `return_meters`). Whoever died of thirst would otherwise land dying. A lower maximum of health kept by a promise stays.

**D3. What the bag keeps.** As after a capture: keepsakes are memories and stay, and the pieces of the secret belong to the party and stay in the bag, because there is no ground to lay them on. What was learned stays: it is not carried.

**D4. Once.** `SurvivalMeters.came_back` is synced, so each screen can say it, and is kept with the run (`RunSnapshot`).

**D5. Leaving is no way round it.** Until now a dead player who left and joined again after 90 s was somebody new, alive, at once. That was worth more than the return and cost nothing. The run's keeper already held the part of a player who died and left (`seguir-juntos`), only for a run gone on with; now it is given back in any run. A player who was alive when their 90 s ran out still joins as somebody new.

**D6. Mourning.** Each of the living carried the death as a lower ceiling of morale. They put it down for whoever is back: one mark of the island the party leaves. The libreta counts the dead as the party lands, so a friend who is back gets no page, and one who dies for good later does.

**D7. What is said.** The dead read above their keys whether they come back. The living read it 5 s after the death, since the death itself has no words (body-tells "Death moment"). At the landing everybody reads who is back.

**D8. Disconnected at the landing.** They stay dead and may still come back later. Alive, they would lie on the beach with 30 health and nobody at the keys.

## Known limits
- A death late in a crossing costs a few minutes and the bag. A party that dies together still loses the run.
- After the last landing there is no next island, so a death on the last one is for good.
- A host whose run is already kept open by another copy of the game keeps no file, and there a dead player who leaves can still join as somebody new.

## Measured

The run bot (attentive) played seeds 1 to 12 twice, with and without the return, as two and as four players. "Wait" is from the first death to that player's return or the end of the run, over the runs with a death.

| | Runs landed | Alive at the end | First dead's wait, average | Longest |
| --- | --- | --- | --- | --- |
| Two players, before | 7 of 12 | 13 of 24 | 5.8 min | 13.1 min |
| Two players, with the return | 8 of 12 | 16 of 24 | 1.9 min | 2.5 min |
| Four players, before | 5 of 12 | 16 of 48 | 15.2 min | 30.4 min |
| Four players, with the return | 8 of 12 | 24 of 48 | 10.1 min | 26.2 min |

Twelve runs a row is few: the wait and the direction are clear, the size of the change in wins is not. The long waits left are parties that never reach another island after the death, or take most of half an hour to: stuck by thirst, or sent back by the coast guard. Nobody comes back then, by D1's rule. The bots' four-player parties mostly die of thirst.
