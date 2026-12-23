## Context

Teammates were drawn 0.1 s behind, by the time their states arrived. Animals and companions had no drawing of their own: the synchronizer wrote their `position` ten times a second. Everything travels in unreliable packets, so a lost one leaves a hole.

Two copies, one minute of walking and a dog run in circles by the host at 5 tiles a second, before and after (`tools/net/bad_line.py`; one way / jitter / loss):

| what the client sees | casa 15 ms / ±5 / 0 | movil 30 / ±30 / 1 % | cuba 75 / ±50 / 2 % | mala 120 / ±100 / 5 % |
|---|---|---|---|---|
| the dog: jumps a minute | 458 → 0 | 435 → 0 | 387 → 0 | 360 → 9 |
| the dog: biggest jump, px | 9 → 0 | 19 → 0 | 33 → 0 | 32 → 10 |
| the dog: longest stop, ms | 117 → 0 | 223 → 0 | 404 → 183 | 654 → 366 |
| the dog: behind the host, ms | 90 → 100 | 120 → 130 | 180 → 200 | 300 → 310 |
| a friend: jumps a minute | 0 → 0 | 9 → 0 | 4 → 0 | 65 → 4 |
| a friend: behind the host, ms | 140 → 110 | 170 → 130 | 220 → 210 | 310 → 320 |

## The lines

What each line of `tools/net/bad_line.py` stands for. Delays are one way; a ping is twice that and the jitter.

| line | delay / jitter / loss | what it stands for |
|---|---|---|
| misma-casa | 0 / 0 / 0 | the same house |
| casa | 15 / 5 / 0 | two houses of one city on cable or fibre |
| lejos | 55 / 8 / 0.2 % | two good lines an ocean apart; Paris to Miami is about 107 ms there and back (hatsnet.io) |
| movil | 30 / 30 / 1 % in twos, a stop of 0.15 s every 8 s | a good 4G phone: 25 to 40 ms there and back at the median, over 100 when it changes antenna (Rohde & Schwarz, 2020) |
| cuba | 75 / 50 / 2 % in threes, a stop of 0.3 s every 6 s, 3.5 Mbit/s up | ETECSA's mobile data: 148 ms there and back, 4.3 Mbit/s down and 3.5 up (speedgeo.net, October 2025 to September 2026) |
| mala | 120 / 100 / 5 % in fours, a stop of 0.5 s every 5 s | a phone at the edge of its signal |

The delays and rates are measured ones. No source we found gives jitter, losses or stops for a phone, so those are our own guess, on the hard side.

## Decisions

- **D1. The host's physics step is the time.** A state says at which physics step it was true. The step count goes with the simulation, so a body that walks evenly is even against it; the wall clock at the moment of sending is not (two steps may fall in one drawn frame). It is one whole number, 3 to 5 bytes.
- **D2. One clock a session (`HostClock`), for everything drawn.** A dog that bites a friend and the friend are drawn at the same moment. It learns from the players' states only: they come every 0.05 s, all the time, and an animal at rest does not.
- **D3. The quickest state of the last 2 to 4 s is the line's length; the rest is lateness.** No round trip is measured and no clock is set. A line that gets longer, or a host whose steps fall behind its clock, is taken as it is within that time; a host that stood still (a state 0.75 s later than the quickest) starts the time again at once. How uneven the line is stays known through that: each wait is kept as it was against the quickest state of its own moment, so a client whose own game or line stood still for a second and a half is not drawn a quarter of a second late for five seconds after.
- **D4. The wait covers four states of five, not nearly all.** With the 95th in hundred a cuba line was drawn 50 ms later for the few that come latest. A bite seen late is a bite taken, so those few are carried over instead (D5). Losses count as lateness by themselves: the wait is from a state's own time to the arrival of the next.
- **D5. Carry on for 0.15 s, then hold.** Three lost states in a row. A thing that turned meanwhile is off by a tile at most, and the error goes in about 0.15 s instead of one frame. Longer than that and a friend who stopped at the shore is seen in the water.
- **D6. The drawn time runs at most a tenth faster or slower than the host's** while the wait changes. Nobody sees a walk a tenth faster; a jump of the time is a jump of everybody.
- **D7. A step of over 3 tiles at over 20 tiles a second is a jump.** Landings, drops, a creature put elsewhere. The fastest thing that moves by itself runs at under 10 tiles a second, and a friend whose cut ended catches up at under 32 but not over 3 tiles in a state.
- **D8. `position` on a client is where it is drawn.** Prompts, pointers, sounds and album sightings read `position`, and they should agree with what the player sees. The host judges every reach by its own places, as before.
- **D9. States of what an animal is doing (its windup, a blow, a bark) are not held back.** They act the frame they arrive, ahead of the place by the wait. A bite's warning is worth more early than in step.
- **D10. The pace of sending follows change.** 20 times a second while something moves, for the same smoothness as a friend; for 0.4 s after the last change, so the end of a walk is said eight times over; then twice a second. A full island has many animals and few of them move at once. The synchronizer reads the new interval in the same frame, so a change goes out at once.
- **D11. A patrol on its loop is not walked along states.** Every peer already runs the loop from its synced clock (guardacostas-stealth decision 10). When an alert takes it off the loop, its drawing settles from where the loop had it to the host's places in a few frames. Its heading along one side of the loop differs in its last digits from step to step, which kept it at the quick pace nine tenths of its lap; it now turns only when it turns. While everybody sits at the dominoes the host's clock runs six times faster and a client's does not, so for that time the boat is sent as anything that moves.
- **D12. Not done: moving the client's animals to the host's present.** Carrying everything on by the whole delay all the time would show a dog where it probably is now, and wrong at each turn it takes. Fair dodges are a rule for the host, in a change of its own.

## References

- **Don't Starve Together** (closed source; Klei's "Network and Performance Troubleshooting Guide" and the forum topics "Movement prediction settings for DST" and "Help on lag compensation"; `docs/REFERENCE_DST.md`, hosting): the player chooses between "Predictive" (moves at once, stands a little off from where the server has them) and "None" (waits for the server). Players leave it off for fights, because with it on they are bitten where they no longer stand. Rejected: the choice; the owner's rule is one game that works. Borrowed: the lesson that what hurts is the bite, not the walk, which is why D4 prefers less delay to a perfect walk, and Klei's advice of a ping of 150 or below as a yardstick for the review. Its server also sends 15 times a second by default; ours sends what moves 20 times.
- **DCSS**, the web version (`tileweb.cc`, `_update_int`, `TilesFramework::_send_player`): each value is sent only when it differs from the last one sent, with a full send for whoever arrives. Borrowed as D10's idea: what does not change costs little. Rejected: sending nothing at all, because our packets get lost.
- **Shattered Pixel Dungeon** (`CharSprite.move`, `moveInterval`, `PosTweener`): the rules move a creature a whole cell and the sprite walks there in 0.1 s. Same split as D8: the drawing walks between known places and never leads the rules.
- **Brogue CE** (`Recordings.c`, `recordKeystroke`, `recordMouseClick`): a run is kept as its inputs with the seed and played again. That is what our intents are for the host; it does not serve for what the host decides, because a client does not have the host's dice. Nothing borrowed.
