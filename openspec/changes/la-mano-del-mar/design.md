# Design: la-mano-del-mar

## What ends the carried novice's runs

Traced run by run on main 8986063d (`--policies=novice --party=1 --meta --events`), 40 seeds, 2 wins.

- 17 of the 38 losses are on the last bar, most of them landing there with the raft at 0 to 25.
- The raft gets there spent. This player mends it to about 55 and sets out. Every landing then wears 30 to 50 off it, more than most crossings take.
- On the bar the level's extra driftwood lies all round (18 pieces at level 8) and there is no rope. A mend is a stick and a rope, and a raft under 30 may not launch. So the player waits out the tide beside wood that is no use, thirsty, and the tide sends the raft off at 5 or 10.
- The norte hardly touches this player: it stood at level 0 on most of its islands, because it leaves as soon as the raft floats.

## Decisions

- **D1. The raft, not the norte or the reefs.** Tried on the same seeds, level 8:

| Setting | Wins |
| --- | --- |
| main 8986063d | 2 of 40 |
| hits −32% alone | 1 of 17 |
| landing wear −50%, hits −24%, coconuts | 4 of 23 |
| the same with the norte's clock twice as long | 5 of 22 |
| landing wear −80%, hits −40% | 9 of 40 |
| the same with coconuts | 10 of 40 |
| landing wear −50%, hits −20%, coconuts, rope on the bar | 7 of 24 |
| landing wear −60%, hits −40%, rope on the bar | 16 of 40 |
| the same with coconuts | 19 of 40 |
| landing wear −80%, hits −40%, coconuts, rope on the bar | 23 of 40 |

  "Coconuts" is the share of the late reefs' coconuts taken before the ramp thins them, and two coconuts on the bar. Each step is noisy (three wins either way at 40 runs), but the direction is clear: the rope is worth the most, and it only pays when the raft arrives.
- **D2. Left out.** The norte's clock and the coconuts: neither moved the wins by more than the noise, and each is one more rule to explain.
- **D3. Shipped:** landing wear −10% a level, hits −5% a level, a quarter of a rope a level on the last bar. Measured below.
- **D4. Only by level.** Everything is a factor of 1, or nothing laid, at level 0. The four parties the targets already covered play at level 0, so their runs are the same second for second (checked below).
- **D5. The rope lies by the wood.** Beside the wrack line's sticks, on the same ground (sand, or the buoy's deck), one a spot. Not in the build site: the kit for a raftless landing already holds rope there.
- **D6. Boards and leaks are as ever.** The levels ease the party's raft. A leak is answered by plugging it.

## References

- Shattered Pixel Dungeon (`Badges.java`), Brogue CE (`RogueMain.c`) and DCSS (`newgame.cc`) ease nothing between runs, as `la-experiencia` and `la-medida` record. Rejected for the same reason: the owner wants a player who keeps losing to land in the end.
- Don't Starve Together (wiki: Skill Tree): progress belongs to the player's install. Kept as it is: the host's level is the run's.

## Measured

Being measured on main 4835e2b8; the table goes here before this merges.
