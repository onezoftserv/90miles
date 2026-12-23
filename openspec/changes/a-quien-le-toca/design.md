# Design: a-quien-le-toca

## References
- **Don't Starve Together** (wiki page "Emote"): a chat command makes a character wave, dance or sit, and the page gives it no effect in play. Borrowed: something to do with one another that changes nothing in the rules. Rejected: a list of gestures to learn.
- **Shattered Pixel Dungeon, Brogue CE, DCSS:** played alone. Nothing borrowed; no code was read for this.

## Decisions
1. **Rock, paper, scissors, not a test of reflexes.** Nobody needs to see the other's press in time, so a slow line is no handicap, and it is over in five seconds.
2. **The host holds the hands.** A client's hand goes to the host alone, and is shown when both are in. A player who does not choose gets one by chance.
3. **The give key.** With an empty hand beside a friend it did nothing. A dare that stands is taken with it whatever is in the hand.
4. **It holds nobody.** They can walk off; so does a blow, a fall or 3 tiles between them end it. It never starts by itself.
5. **The stake is only said.** Making the loser go would be a rule nobody asked for, and the joke is better.
6. **Ánimo:** 4 for each, win or lose, once in 240 s. A death takes 30. It cannot replace looking for morale.
7. **Three draws in a row** and both go.

## Limits
- Ashore only, two at a time. More friends play it as a chain.
- The run bot does not play it, so nothing of it is measured.
