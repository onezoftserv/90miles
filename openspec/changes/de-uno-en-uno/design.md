# Design: de-uno-en-uno

## References
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: one player and a message log, so nobody speaks over anybody. Nothing to borrow. (`reference/` was not cloned for this change.)
- **Don't Starve Together**: `docs/REFERENCE_DST.md` has nothing on how several characters' lines share the screen. Nothing borrowed.

## Decisions
1. **A turn, not a cut.** `MeterVoice` already holds a line for a player who cannot speak and says it afterwards if it still holds. Waiting for a friend is one more reason not to speak now, so no line is lost and none is said late about something that is over.
2. **Your own body first.** Each screen puts its own player's line up at once. It is the one line only that player can act on. The order can differ between screens; the words cannot, since each player's lines are counted apart.
3. **Only friends who are near.** Two friends at opposite ends of the island do not pile up.
4. **Any bubble counts**, also a quick-chat one: a friend's words are worth more than a grumble.
5. **At most two at once**: a friend who began first, and the screen's own player.
