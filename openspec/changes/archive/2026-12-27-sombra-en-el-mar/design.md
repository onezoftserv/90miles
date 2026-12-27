## What was wrong

`MeterVoices._where_key` puts another set in place of a heat line's by where the player is: in the water, by a palm, on an island with no shade. For a rider it did nothing, on purpose ("never at sea, where the water is no place to cool"), so the lines for an island with a roof were said at sea.

## What cools at sea

- The awning (`raft_toldo`) makes the whole deck shade, and Calor falls under it. A raft with one never gets to say these lines.
- Nothing in the bag: `UsePlan.actor_reason` answers `AT_SEA` to whoever has set off, so a coconut or aloe waits for land. (The first draft of these lines asked for both. "Keep characters fresh across runs" found it before they went in.)
- Wet clothes slow the rise. A wave wets them, and nobody can ask for one.
- The water cools as it does ashore, but it holds sharks and a current, so no line sends anybody in.

## Reference games

- **Shattered Pixel Dungeon** (`messages/Messages.java`, `actors/hero/Hero.java`), **Brogue CE** (`Time.c`, `updateEnvironment`) and **DCSS** (`mon-speak.cc`): a line is picked by where its speaker stands. DCSS's monster speech tries a more particular key first (a place, a state) and falls back on the common one. Borrowed: that is what `_where_key` does, one key more.
- **Don't Starve Together** (wiki, "Overheating", "Boats"): a character says they are too hot, and the player has to know what to do; on a boat the answers are what they brought. Borrowed: at sea the answer is what was brought, which here is the awning. Rejected: saying only that it is hot.

## Decisions

1. **One suffix, `_at_sea`,** asked after the water's and before the palm's and the bare island's. A set without one keeps its words, so thirst, hunger and the rest are untouched, and so is El Recomendado, who speaks in slogans anywhere.
2. **Name the awning** where a line has room for it: it is the one answer there is, and it is built ashore, so it has to be said before the next raft. The rest wait for land, as whoever says them does.
3. **No line sends anybody overboard.**
4. **New sets go at the end** of the dialogue: the places kept for the others in a profile or a kept run do not move.

## Solo

The same alone and in company. Every test is one player offline.
