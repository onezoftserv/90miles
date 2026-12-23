## Context

`HudNotice` is one row with one line on show and one waiting. Thirty or so writers use it, each on the player's own machine. It was a child of the inventory strip, so it went wherever the strip went.

## Reference games

- **Don't Starve Together** (wiki pages "Ghost Characters" and "Death/DST"; our notes, `docs/REFERENCE_DST.md`): a ghost keeps playing beside the living, and what is announced to the server is announced to ghosts too. Borrowed: the dead read what the living read.
- **DCSS**: `webserver/webtiles/process_handler.py` (`handle_process_message`) passes the game's messages to every receiver, whoever plays and whoever watches alike, and `tileweb.cc` (`_send_everything`) gives a newly come watcher the same message window. Borrowed: no second, poorer list of news for whoever watches.
- **Brogue CE** and **Shattered Pixel Dungeon** are played alone; their logs end with the player. Nothing to borrow, and it is what our solo run does.

## Decisions

1. **All the lines, not a chosen few.** The writers that speak of the player's own body (a hot head, food stolen, a skill learned) stay silent by themselves once it is dead, all but the hat's in a squall (`WornWatch`), which now asks. What is left is what the party shares. A list of what a ghost may read would be one more thing to keep right with every new notice.
2. **The row stands beside the bag, not in it.** `RunHud` takes it out of the strip when it is made; the strip still says when it shows. No writer changes.
3. **Over the ánima's window**, 2 px clear of it, with `HudNotice.stand_over`, as it already stands over the three hands.
4. **The resting line goes.** What the coconut in a dead player's hand would do is no use to them.

## Risks

- One more line in the busiest corner of a dead player's screen. It comes and goes, and the window under it does not move.
