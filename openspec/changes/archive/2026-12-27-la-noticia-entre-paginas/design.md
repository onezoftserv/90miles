## What was wrong

`una-pagina-tras-otra` gave the row one line of pages. A page came as soon as the row had no ALERT on it, and news is ranked under an alert, so a page ending let the news up at the start of a frame and the next page covered it at the end of the same frame. News waits 8 s at most in the row's one slot, and a page takes 6 s: with three pages it was dropped, or pushed out by the next piece of news.

## Reference games

- **Brogue CE** (`IO.c`, `message` and `displayMoreSign`): a message that must be read stops the others until the player has seen it. Borrowed: what is on show is let finish. Rejected: asking for a key, because our clock does not stop.
- **DCSS** (`message.cc`, `msg_channel_type`): lines have ranks and a log keeps them all. Borrowed before, the ranks (`en-la-mala`). The rank says who may interrupt; it does not say that a hint may cut news short.
- **Shattered Pixel Dungeon** (`GLog.java`, `GameLog.java`): several lines stay up together and old ones leave by the top. Rejected: the row is one line over the hotbar, and a log there would cover the ground.
- **Don't Starve Together** (wiki, "Announcements"): what the player says and what the server tells are in two places, so neither cuts the other. Not followed here for the same reason: there is one row.

## Decisions

1. **The page waits, the news does not move up.** A hint is as true six seconds later. Its own time and its place in the line stay as they are.
2. **No new rank.** News still waits for an alert, a page still shows as an alert, and a danger still covers both. Only the start of the next page looks at what is on the row.
3. **The raft's line keeps its rule** (it speaks when the row is free): between two pages the row is free for a moment, and now that is enough. It comes after the first page, about six seconds after landing.
4. **Mended means known.** The line says two things, how much and how it is mended. When the raft's points go up before it was said, both are known.
5. **The storm's second line** keeps its first half, what is seen, and leaves the news to the other. The joke is a new one, checked against `docs/JOKES.md` (a black sky as a blackout is Tania's).

## Solo

All of it is each player's own screen, and every test is one player offline.
