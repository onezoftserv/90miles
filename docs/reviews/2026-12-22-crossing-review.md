# Crossing review, 2026-12-22

The questions: is there always something worth deciding at sea, do the events repeat or pile up, does each loss read as fair, and is anyone aboard left with nothing to do? Method: the run bot played 239 crossings on bc4872c2c (98 careful solo, 90 as a solo novice, 51 with four riders; seeds 21 to 40), each writing down its beats, every hit on the raft and its cause, what each rider was doing second by second, and every line the HUD showed. A middle and a last crossing were watched on screen. The bot paddles, plugs, shoos, holds on and ties down. It does not fish, stand lookout or chat, so its idle time is the most a rider can have, not the least.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | The warning is on the screen's one line, and other messages sat on it. 28 of 156 shark fins and 22 of 79 squalls struck with their call never shown, or shown under a second and a half. Launching under a running squall gave 10 s to tie down, and the line spent them on the Gulf Stream | `el-aviso-primero` |
| 2 | Three of four riders have nothing asked of them, and nothing says what they could do. Riders were free 77 to 79% of the time in short and middle crossings, up to 107 s in a row. A lookout sees rocks, fins and squalls 2 s sooner, and the only sign of it in the game is a 5-pixel square at the bow | `las-manos-libres` |
| 3 | Sunstroke, which mostly comes at sea, blurs the warning line with everything else. A swell was called and could not be read | `el-aviso-primero` |
| 4 | "¡Aleta! Por la izquierda." never said what to do. Only the boss's line told you to shoo her | `el-aviso-primero` |
| 5 | "¡Amárrate, que ahí viene!" left after 3 s with the rider still loose and the squall 7 s away | `el-aviso-primero` |
| 6 | The libreta's pages open over the sea in front of the raft while something is bearing down | `el-aviso-primero` |
| 7 | Middle crossings run long on the same three things: rocks, debris and flotsam. 35 of the 103 had eight or more in a row with nothing else between them, and about half of the rocks and debris pass off the raft's course and ask nothing | `lo-que-pasa-flotando` puts something to look at between them; the hazards are as they were |

### Played again with `el-aviso-primero`

The same 188 solo crossings, beat for beat: 119 fins and 65 squalls. Calls nobody could read went from 43 to 1, a fin called in the same seconds as a squall. Swells and waterspouts were read every time before and after. The bot reads the plan and not the line, so its results did not move: 7 of 20 careful, before and after. What the calls are worth to a person is for a playtest. Logs: `crossing-review-2026-12-22/` in the project's files.

## What holds up

- The gap between two things that ask for something is 7 s at the median and 14 to 21 s at the ninetieth percentile. No crossing piles more than the line can call, once the calls come first.
- The special events do not repeat inside a crossing, and the meetings (bottle, castaway, shoal, turtle, other raft) are spread evenly over runs.
- Nobody was caught by the cutter while tied down or on its dark side.
- Two careful runs died at sea of thirst, with the warning on the meter for minutes. That is fair.

## For the difficulty owner

Not changed here, because they move numbers.

1. *(Answered by `jalen-parejo`: the raft's ropes, pulled tight before it, take up to four tenths off.)* The squall is a tax. It takes 30 of the raft every time, 7.7 a short crossing and 25 to 30 on the last one, the largest loss on both, and nothing aboard lowers it: tying down saves the rider only. It would be a decision if someone could take something off it, for instance by lowering the sail or keeping the bow to the wind with a paddle.
2. A raft that breaks early on the 150 s last crossing is a certain death that takes 20 to 60 s to arrive, unless two pieces of driftwood are aboard. Four of 13 careful last crossings broke.
3. The Strait thins out after the cutter: its window clears the beats round it, and the gap between asks grows to 21 s at the ninetieth percentile, on the crossing that should be the tightest.
