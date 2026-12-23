# Design: al-bate

## References
- **Shattered Pixel Dungeon** (`Hero.java`, `Combo.ParryTracker`): the player readies a parry and the next blow that comes is turned. Borrowed: one answer to one thing coming. Rejected: readying it beforehand; here the moment is the game.
- **Brogue CE** (`Items.c`, `projectileReflects`, `reflectBolt`): a bolt may be sent back at who fired it or off to a random side. Borrowed: it flies on from the one it reached. Rejected: the dice. Early and late send it to one side and the other, so it can be learned.
- **DCSS** (`beam.cc`, blocking with a shield): a chance to block, nothing for the player to do. Nothing borrowed.
- **Don't Starve Together**: (wiki page "Boomerang/DST"): the returning boomerang is caught with a key as it arrives, and hurts whoever misses. Borrowed: a press at the arrival. Rejected: the hurt.

## Decisions
1. **No new button.** It is thrown with the give key and hit with the attack button, the two that already mean that.
2. **Doing nothing is a catch.** The commonest reason to throw a coconut at somebody is that they are thirsty.
3. **Coconuts.** There is one old baseball in the game and most runs never see it; every island has coconuts and driftwood. The baseball flies farthest, so finding it means something.
4. **It is not spent.** Batting a coconut costs the walk to fetch it. Bursting it was the first idea: funny once, and then nobody plays with a drink.
5. **The host times the swing and allows for the connection** (ENet's own round trip, at most 0.4 s). Taking the client's word would be simpler; the project's rule is that the host decides.
6. **The others are told who has a stick in hand.** Only the host and the player themself knew. It is one flag, sent when it changes.
7. **Little morale, and rarely** (as `a-quien-le-toca`): it is worth a round while waiting, not a way to live on.
8. **It makes noise,** as far as a swing that lands. Playing at night with a guard ashore is a choice.

## Limits
- Ashore only, like every throw. On an island change the ball in the air stays behind.
- Whether the timing is fun needs people, and hands at two houses: `docs/PLAYTEST.md`, question 18.
- The run bot does not play.
