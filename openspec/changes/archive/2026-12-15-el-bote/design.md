# Design: el-bote

## References

- **Don't Starve Together** (the owner's ask for its animation patterns; the wiki does not document loot motion, so this is [unverified] and from the game as played): loot launched from a kill or a hammered structure arcs out and bounces where it lands. Borrowed: one landing bounce. Rejected: physics rolling, which would move where an item lies.
- **Shattered Pixel Dungeon** `sprites/ItemSprite.java` (`drop()`: a dropped item is drawn falling with a short hop onto its cell): borrowed the hop drawn on top of a position that is already final.
- **Brogue CE** and **DCSS**: items appear in their cell; nothing to borrow.

## Decisions

- D1. `bounce_left_s` is a second clock after `fly_left_s`, so the loot-fling arc and its test keep their meaning.
- D2. The hop is `round(sin(PI * t) * 3)`: whole pixels at native resolution.
- D3. The overflow remainder still lies at the player's position (host rule unchanged); only `from` is set, to the hands, 10 px up.
