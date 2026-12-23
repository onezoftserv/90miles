## What was wrong

`RouteWords` and `RumboWords` each kept its own list of pages and its own clock, and each wrote on the row as an alert the moment its clock said so. An alert goes over an alert at once, and what it covers is gone (only news and refusals have the waiting slot). So of two that speak within six seconds the first is lost, and a page began its six seconds under the black of the arrival.

## Reference games

- **Shattered Pixel Dungeon** (`ui/GameLog.java`): lines go into a log of several rows and older ones move up. Rejected: the row is one, by design, and the libreta keeps what matters.
- **Brogue CE** (`IO.c`, `message` with `REQUIRE_ACKNOWLEDGMENT`, `displayMoreSign`): a line that would push out one not yet read stops the game with "--MORE--". Borrowed: nothing is pushed out unread. Rejected: stopping the game, which nobody can do in co-op.
- **DCSS** (`message.cc`, `msgwin_clear_temporary` and the "more" prompt): the same, by channel.
- **Don't Starve Together** (wiki, "Character quotes", "Announcements"): announcements stack at the top and each stays its time. Borrowed: each stays its time.

## Decisions

1. **One queue, on the row.** `NoticePages` hangs from `HudNotice`, so whoever has pages to say shares it. In order of arrival, and all the pages of one before the next's.
2. **It looks last in the frame.** A warning that stands (the crabs gathering) looks at the row before it, so a hint's next page waits for the danger to pass.
3. **An answer to the player's own act does not wait.** What a lookout shows goes over what is there; the rest comes after. Turning the heading, or its being held, drops what was left to say of the fork.
4. **Said again once.** A page covered by an alert before three seconds in the light goes back to the head of the queue. Once only, so two warnings in a row cannot make a hint nag.
5. **Away from the island it is forgotten.** Before, the second page of a hint could come up at sea.
6. **The lines of a party sent back** (`RunHud._say_returns`) keep their own order; a page they cover comes back by itself, so they no longer carry it.

## Solo

All four tests are one player, offline, one of them in the real shell on the second island.
