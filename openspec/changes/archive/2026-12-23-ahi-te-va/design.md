# Design: ahi-te-va

## References
- **Shattered Pixel Dungeon** (`Item.java`: `AC_THROW`, `doThrow`, `cast`, `onThrow`): any item can be thrown at a cell the player picks, and lands there. Borrowed: anything can fly, and what nobody takes lies on the ground as it was. Rejected: picking the cell. In real time the way one looks is aim enough.
- **Don't Starve Together** (wiki page "Don't Starve Together"): what could be read of it there says nothing of passing things through the air, so nothing is borrowed from it here.
- **Brogue CE, DCSS:** played alone, so nobody to throw a drink to. Not read for this.

## Decisions
1. **The same key.** Give, throw and set down are one idea, "this leaves my hands", and the item's line says which it is now: Dar, Lanzar, Soltar. No key to learn, nothing new on a gamepad or a phone.
2. **Aim by looking.** Within 50 degrees of the way the player is drawn looking, the nearest friend. Whoever wants to set something down near friends turns away.
3. **6 tiles.** Farther than an arm, well inside the screen, and short enough that the party still gathers.
4. **Free hands catch it.** The host decides, from what the friend is doing: a timed job or a rest means they do not. It cannot be missed by bad luck or a slow line. The joke costs a press to pick the thing up.
5. **Nothing gets lost.** A friend in deep water always catches it. A wreck's walls stop a throw before it starts.
6. **It hurts nobody.** A knife to the head is a joke here, not damage: a co-op game with a throw that hurts is a different game.
7. **The call at most once in 20 s** for each thrower, so emptying a bag to a friend is not a speech.

## Limits
- Ashore only, like the hand-over. At sea hands belong to the raft.
- Companions are fed by hand as before; nothing is thrown to them.
- The run bot does not throw, so nothing of this is in its numbers.
