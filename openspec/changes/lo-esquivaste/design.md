## Context

Every strike in the game has a tell the player answers: step back, hit its nose, get out of the water. The host runs the clock of it. For a client the tell starts late by the way there, and their answer comes late by the way back, so a 0.7 s tell on a line of 0.25 s there and back leaves 0.45 s.

Ten steps back from a moray, each 0.04 s later than the one before, so that some are in time and some are not (`tools/net/bad_line.py --acts dodge`; the lines are in `sin-brincos`'s design.md). Of those where the client's player was out of its reach, on their own screen, when they saw it strike, how many were bitten all the same, before → after:

| line | misma-casa | casa | lejos | movil | cuba | mala |
|---|---|---|---|---|---|---|
| the client, bitten of those out of its reach | 1 of 6 → 0 of 6 | 2 of 6 → 0 of 6 | 3 of 5 → 0 of 4 | 1 of 5 → 0 of 5 | 3 of 5 → 0 of 3 | 2 of 4 → 2 of 4 |
| the host, the same | 0 of 7 → 0 of 7 | 0 of 7 → 0 of 7 | 0 of 7 → 0 of 7 | 0 of 7 → 0 of 7 | 0 of 7 → 0 of 7 | 0 of 7 → 0 of 7 |

All six lines: 12 of 31 before, 2 of 28 after. The two that are left are on a phone at the edge of its signal, whose line is late by more than D5 allows for.

## Decisions

- **D1. The harm waits; the tell and the strike as drawn do not.** The friend sees the strike one way late; where they stood at that moment comes to the host the other way late. So the harm is judged a whole way after the strike began, with where they were when they saw it. The tell fills at its own pace, `windup` stays at 1 while the harm waits, and 1 is drawn as the strike let go. Holding the drawn tell full instead was tried first: a player who left while it was held was bitten when they already stood a tile and a half away on their screen. Stretching the tell would move the moment they learned.
- **D1a. An animal that moves while it warns.** The harm waits only at the end, with the animal already where its strike takes it: the shark is at its quarry with its jaws out (state `STRIKE`, held for the line and passed in one tick when nothing waits), the hammerhead beside them, the needlefish at the fire. Whoever is out of the water, or away from the light, before the harm falls is not hurt. The strike picture and its sound then belong to `STRIKE` and to what follows it, and play once for both. An animal that lies in wait (the moray, the boa, the crocodiles) waits in `RISE` and only then goes on to `SINK`: `CreatureBrain.shown_state` says which state it is drawn and heard in, so that its widest jaws and its snap come as it bites and not a line later. The leash is not asked again once the shark has lunged: the lunge itself may go past it, and whoever fled from a circle is bitten where they always were.
- **D1c. A bird that is ready is not a strike.** The pelican and the frigatebird fill their warning and then wait for a fish to take. Theirs is drawn full until they dive.
- **D1b. What it costs.** The hurt shows as much later as the line is long, after the lunge was seen. That is where a slow line has to show somewhere, and a late mark hurts less than an unfair one.
- **D2. Only for the one it strikes.** The host's player and anybody on a better line are struck at their own moment. Beside a friend on a slow line one sees the animal lunge and their hurt a blink later.
- **D3. The line is measured from the game's own messages.** A client says the newest physics step it has seen; the host subtracts. That has everything in it: the way, the wait for the next state, the frame it was drawn in, the frame it was answered in. The transport's own round trip has only the way, and v2 changes the transport.
- **D4. The mean and the usual unevenness, over about half a second.** Of a line that swings by 0.1 s, the mean alone would fail every other time; the worst case would hold every strike for the one state that got lost.
- **D5. At most 0.35 s.** That covers a phone's line in Cuba (0.15 s there and back, measured by speedgeo.net, and its jitter). It is also all a changed copy of the game can win by lying.
- **D6. What does not wait.** Things whose warning is a second or longer and whose answer is a press (the cutter's light, lightning, a rock at sea, the thieving birds): 0.2 s of 3 is not what they fail by. A hazard that hurts by touching (urchins, jellyfish, fire): the player's own steps are what decides, and those are exact.
- **D7. Not taken: going back in time.** Shooters judge a shot against where everybody was drawn on the shooter's screen. For a swing it is not needed here: a swing at an animal that runs past landed in all tries on every line but the worst, because arms are long and animals come to you.

## References

- **Don't Starve Together** (closed source; `docs/REFERENCE_DST.md`, "Kiting", the wiki's "Kite": step away in the windup, hit in the pause; the forum topics "Help on lag compensation" and "Movement prediction settings for DST"): the same dance, and its players say what goes wrong on a slow line: they are bitten where they no longer stand, so they turn prediction off and move late instead. Borrowed: the dance. Rejected: letting the player choose which way to suffer.
- **Shattered Pixel Dungeon** (`Actor.process`, `Hero.act`, `Hero.ready`): time stands still until the hero has answered. Borrowed as D1's rule: whoever is struck always had their turn first.
- **Brogue CE** (`Time.c`, `playerTurnEnded`; `Monsters.c`, `monstersTurn`): monsters move once the player's turn has ended. The same.
- **DCSS**, the web version (`tileweb.cc`): a turn game over a line; a slow line makes it slow and never unfair. The same.
