## What was wrong

`MeterVoices._know_how_key` asked what is in the bag and how thirsty the player is, and never where or when. `SolarStill.sunny` knew: daylight, no rain, no fog, no norte's grey sky, no shade.

## Reference games

- **Shattered Pixel Dungeon** (`journal/Document.java`, the pages of `ADVENTURERS_GUIDE`): a tip lies on the floor where it can first be used. Borrowed: when, not only what.
- **Brogue CE** (`Items.c`, the item's own description) and **DCSS** (`hints.cc`, `learned_something_new`): hint mode speaks once, at the event that makes the hint true. Borrowed: once, and only when true. Ours was once but not when true.
- **Don't Starve Together** (wiki, "Characters", the quotes): a character comments on a thing for the state it is in, wet, burning or empty. Borrowed: the sky decides what is worth saying.

## Decisions

1. **The tip and the still ask the same question,** `SolarStill.sun_out`, so they cannot come apart. Shade is not asked: the line itself says "in the sun, not the shade".
2. **It waits and is not lost.** It is marked as said only when it is said.
3. **Ashore is `CoopSession.off_island`,** which already keeps the island's warnings from whoever is at sea.
4. **The pot's tip stays as it is:** it wants a lit fire within three tiles. The raft's stove is not one of the lit fires (`RaftStove`), so beside it the tip is not said, though a jug distils there too.

## Solo

All the tests are one player, offline.
