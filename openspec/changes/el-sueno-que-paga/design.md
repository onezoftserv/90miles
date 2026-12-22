## Reference games

- **Shattered Pixel Dungeon** (`Hero.rest`, `Hero.checkVisibleMobs`): resting is a button anywhere and is interrupted by what matters. Borrowed: waking the sleeper for something they can act on, here a fire about to die.
- **Brogue CE** (`autoRest` in `Time.c`): it stops by itself once there is nothing more to gain. Borrowed: the screen says when enough is slept. Rejected: getting up by itself, because the night still has to pass.
- **DCSS** (`can_rest_here` in `nearby-danger.cc`): a refusal names the thing in the way. Borrowed: ours names what a fire takes.
- **Don't Starve Together** (wiki: *Tent*, *Campfire*): the fire's size shows how much is left and the player feeds it in time. Borrowed: feeding as the night's small job. Rejected: finding the numbers on a wiki.

## Decisions

- **D1, words and not numbers.** The paid sleep and the small fire are both 150 s. Making either longer or shorter is the difficulty owner's; waking the sleeper in time to feed the fire makes the same numbers work.
- **D2, woken only with wood in the bag.** Without it there is nothing to decide, and a sleeper is better left asleep. Once each time they lie down: whoever lies down again without feeding it has chosen.
- **D3, the tip once a night and only when it is good advice.** Not with the raft built (leaving is better), not with little night left, not under a threat.
- **D4, the host's count, sent at the edges.** One number when a player lies down, gets up or joins; the client's clock adds the rest. Nothing is sent every step.
- **Solo.** One player is the whole party: everything here is written and tested for one, offline.
