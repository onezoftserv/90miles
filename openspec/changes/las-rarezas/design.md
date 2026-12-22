## Decisions

1. **The GPS steers one crossing, it draws no map.** The docs say "shows your real position once: overshoot insurance". A position on a map tells the player nothing they can act on; holding the course is the insurance itself, and uses a rule players already meet (`CrossingDrift`, a navigator aboard).
2. **A crossing with no current keeps the reading.** Spent on a coast raft it would do nothing, and the player could not know why.
3. **It lies where a battery always is.** Batteries elsewhere are rolls; a GPS with no battery on the same island is a weight carried on a hope, which is fine as a choice but not as the only case.
4. **The pump is carried, not fitted.** A fitting would compete with the raft's other fittings. Two pumps bail no better than one: it is the rider's hands that run out.
5. **A cigar's puff is seen by the fire's own rule** (how near the shore, how dark), once a puff. The `SMOKE` effect reached the event bus but no boat ever read it.
6. **Pages are a found text that is also tinder.** Burning and reading are the two uses the game already has. A sheet read is not spent; a sheet burnt is. Nothing else was needed for "which do they burn first".
7. **No real paper is named.** The masthead is a red bar, and the pages quote nobody.

## Reference games

- **Shattered Pixel Dungeon** (`items/stones/StoneOfIntuition`, one-use knowledge) and **Brogue CE** (`Items.c`, `readScroll`, magic mapping): knowledge as a consumable. *Borrowed*: one use, spent on success only. *Rejected*: revealing a map.
- **DCSS**: not searched for this change; nothing borrowed.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, boats and leaks). *Borrowed*: a leak is bought time against, not cured, by gear in a crew member's hands. *Rejected*: a separate water level aboard; the raft's integrity is the one number.
