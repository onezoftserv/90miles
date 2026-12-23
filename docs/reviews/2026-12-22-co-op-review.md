# Co-op review: what each player is doing, 2026-12-22

Question: does each of two or four players have something worth doing, do they need each other, what does a downed, late or less skilled friend do meanwhile, and can they point things out without voice chat? The crossings are reviewed separately and nothing at sea was changed here.

**Method.** The rules and the code read; two and four careful run-bots over 12 whole runs each (seeds 1 to 12); 4 more runs each (seeds 2 to 5) with one, two and four players, timing what every player was doing; the new lines looked at on screen. No people played, so nothing here says whether it is fun. A bot does not explore, talk or help as a person would: read its times as "nothing was needed of this player", and its rescues as a floor.

## Findings, worst first

| # | What happens | What was done |
| --- | --- | --- |
| 1 | A dead friend watches until the run ends. Somebody died in 14 of 24 runs, and the first to die then watched for 11 minutes on average (7 with two players, 14 with four), at most 29 | Put to the owner, who chose one return a run on 2026-12-22: `el-que-vuelve` |
| 2 | Living players could not point at anything, though a dead one could, and a phrase said out of view was seen by nobody | `mira-pa-lla` (#435) |
| 3 | The more players, the more waiting: 38% of the time ashore is spent beside a ready raft with four, 34% with two, 21% alone. Resting makes that time run six times faster, but only once everyone rests, and a player still up was never told that the others were lying down | `te-esperan` (#441) says it. The waiting itself is a matter of numbers and is left alone |
| 4 | The goal row counted your own bag only, so it sent a player for tubes a friend already carried | `entre-todos` (#441) |
| 5 | At sea the third and fourth person aboard are not told what they could do | With the crossings review |

## About the dead friend

- They are not idle by design: they can point, warn and nudge small things (`anima`), switch who they watch, and use quick chat.
- There is a side door. A player who quits and joins again after their body is removed (90 s) comes back as a new, living player (coop-networking "Rejoin after removal"). So the game already lets a dead friend return, if they know to leave. Whatever is decided about returning should decide this too. (`el-que-vuelve`: whoever leaves dead comes in dead.)
- Recommended: one return a run, at the next island, weak and with an empty bag. It changes what death costs and `GAME_DESIGN.md` says "permadeath for the run", so it is the owner's call.

## What works and was left alone

- **Downed:** 90 s in which friends can drag you to shade and stand you up with fresh water; the reviver gets morale for it.
- **Needing each other:** handing things over, "A Papo le hace más falta", two builders on one raft stage, the lookout and the bailer at sea.
- **Late:** a friend who joins mid-run appears at once with the whole state of the run, and the island and the raft's cost grow by their share. *(Not so at sea: played in three windows later the same day, whoever joined while the others were on the raft was left alone on the old island, and the others stood waiting. Fixed by `el-polizon`.)*
- **Dropped:** they have 90 s to take their body back, and the others see who lost signal.

## Not answered

- Whether a less skilled friend has a good time. The rules let the others feed, carry and revive them, but only people playing can say if that is fun for either side.
- Whether four people find enough to do on islands 3 to 6, where little beyond the raft is needed (whole-run review, "Why leave the beach").
