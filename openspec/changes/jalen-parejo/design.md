# Design: jalen-parejo

## References
- **Don't Starve Together** (wiki pages "Leak", "Boat Patch", "Steering Wheel"; `docs/REFERENCE_DST.md` "Boat health and leaks"): a deck with more to mend than one pair of hands reaches. Borrowed: upkeep of the vessel as the crew's work, done with a short hold and undone by the next blow. Rejected: a post that pins somebody to it, and work that must be done or the boat sinks.
- **Shattered Pixel Dungeon, Brogue CE, DCSS:** nobody crews a vessel in them. Nothing borrowed; no code was read for this.

## Decisions
1. **Better in company, never needed.** Two on one rope pull it in 3 s, one in 8 s. Four hands do the four ropes in about 6 s and a lone rider in 32. No rule asks for a second person.
2. **One rule for every hit:** a tenth off for each tight rope, and all go slack. So the squall, which nobody could answer, now can be: 30 becomes 18 with the four. There is work again after each blow, and none left once all are tight: it is a job to finish, not a chore to keep up.
3. **Slack at the start**, so pulling is the first thing free hands can do on any crossing.
4. **A sail that rips** goes past the ropes, or the rip would use them up an instant before the blow it comes with. Leaks and swells go past them too: they have their own answer.
5. **The press goes to what is nearer:** the ropes are at the corners and the paddles at the middle of the sides, 13 px apart, with the same priority, and a rope is taken only from 9 px or less. So a rider who has not moved still ties down with one press. Fins, swimmers, flotsam and leaks come first, as ever.
6. **The third and the fourth hear of it first** (`CrossingJobs`), the first two last.
7. **State:** `CrossingRopes` follows `CrossingSwell`: the host keeps who pulls, the play state carries it, clients draw the pulling on between messages. A joiner has it with the host's next state, at most a moment after the snapshot.

## Numbers
Careful bot (`--policies=attentive --sight=11`, seeds from 21), leaving the ropes alone (`--ropes=0`) and pulling them:

| | runs | landed without | landed with |
|---|---|---|---|
| 1 player | 20 | 7 | 8 |
| 4 players | 8 | 3 | 4 |

One run more each is no difference at these counts. The bot always has the four tight for the squall, the most a player can get: a raft that lost 30 loses 18. Much of that never reaches the next island, because the landing already takes an unhurt raft down to its lashing's share (`Lashings that hold`). What kills runs is still thirst.

## Limits
- Whether it is fun to pull is for a playtest (`docs/PLAYTEST.md`).
