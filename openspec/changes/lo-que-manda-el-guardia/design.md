## What was wrong

`RunHud.said_rects` listed the speech bubbles and not the call windows, which are a layer of their own (`CallWindows`), so the four marks at the view's edge knew nothing of them. `call_avoid_rects` added `local_bubble_rect` alone. Found in a drawn run for four, in English with large letters (seed 3903): names over a call on two pictures, the arrow to the raft on one, a call over a friend's last row on one.

## Reference games

- **Shattered Pixel Dungeon** (`effects/FloatingText.java`, `show` and `stacks`): words that float over the same place are kept in one stack, and those already up are pushed on so that none covers another. Borrowed the idea that whatever is said over one spot is placed knowing of the rest.
- **Brogue CE** (`IO.c`, `flashMessage`): a warning is drawn over whatever is on its cells, then fades back to it. Rejected: here two people talk at once and both are to be read.
- **DCSS** (`mon-speak.cc`, `mons_speaks_msg`): what a monster says is a line of the message log, on its own channel, so nothing can cover it. Not taken: the guard's words belong over whoever says them.
- **Don't Starve Together** (wiki, "Characters"): each character's words float over their own head, and with many of them side by side they do overlap. The same trouble, nothing to borrow.

## Decisions

1. **A call counts as something said.** The marks at the edge ask one list, so there is no fourth rule to remember.
2. **The call gives way to the bubble, not the other way round.** A call already finds a height that is free (`CallWindows.place`), and its tail still points at whoever speaks; a bubble must stay on its speaker's head.
3. **The arrow to the raft waits, the friends' arrows slide,** as they do for a bubble. A call lasts between 3 and 8 seconds.

## Solo

Both tests have one offline player, who says nothing: the words are of somebody on the island and of a soldier.
