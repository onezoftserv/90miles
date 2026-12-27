# Design: hasta-aqui

## References
`reference/` was not cloned for this change. Shattered Pixel Dungeon, Brogue CE and DCSS are for one player: at 0 health the run is over, with no wait. In Don't Starve Together (`docs/REFERENCE_DST.md`) a server whose players are all ghosts counts down before it starts over. Nothing is taken from any of them.

## Decisions
- **D1, a choice, not a shorter timer.** Shortening the 90 s when the whole party is down would move a difficulty number and take away a landing squad's rescue. Holding a button costs nobody anything.
- **D2, each for themself.** A friend's wait is their own; the run ends when both are done, as before.
- **D3, held, and let go first.** 1.5 s, and the button must have come up since the fall: most people fall with it pressed.
- **D4, the client asks.** A player who is down sends no intents, so their own peer counts the hold and asks; the host checks `UsePlan.may_let_go` again.
- **D5, the seconds run out.** The host sets the timer to 0 and lets it do what it does, so a promise still owed stands them up as always.
- **D6, not at sea.** A crossing ends in seconds and lands them: `UsePlan.may_let_go` says no for whoever is off the island, on every peer.
- **D7, always a real hold.** With one press instead of a hold a tap would end somebody's run 1.5 s later with nothing on screen filling, and tapping is the first thing a fallen player tries on a phone.
