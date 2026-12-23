# Design: una-a-la-vez

## Reference games

- **Brogue CE** (`Time.c`, `playerTurnEnded`, the `MB_WAS_VISIBLE` pass): each monster newly in view is told in a line of its own, and with `cautiousMode` the game waits until it is read (`REQUIRE_ACKNOWLEDGMENT`). Borrowed: one announcement each, and each is read. Rejected: stopping the game; ours is real time.
- **Shattered Pixel Dungeon** (`Hero.java`, `checkVisibleMobs`): only enemies interrupt the hero, and the nearest one is the target. Borrowed: what can hurt goes first, then the nearest.
- **DCSS** (`delay.cc`, `monster_interrupt_message`): a monster that comes into view breaks off a long action, and is told in the channel kept for warnings. Borrowed: a warning breaks in, the rest wait.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Examine lines"): one short line overhead at a time, said by the character. Borrowed when `el-album` was made; kept.

## Decisions

1. **What warns**: a kind with damage of its own, or the coast guard. Read from its data (`damage`, `patrol`), so a new animal needs no list.
2. **A warning cuts in on a harmless line after one second**, as every line did before, and has its whole time against any other, a second warning included. Two warnings cannot both be read at once.
3. **The cut line is said again**, once, when nothing else is waiting. It was said once ever, so cutting it was losing it.
4. **Not seen until said.** A kind that waits its turn stays new. Out of sight before its turn comes, it is told the next time.
5. **The player's other words are left alone.** Every other keeper already waits while something is over the player's head; the album was the one that did not. A warning still takes the place.
6. **A call waits for the picture for at most 3 s.** Landing covers it for 2.3 s. Somebody asleep wakes to no old news.

## Solo

The same with 1 player, offline; the tests run with one. With friends each player's own game does this on its own screen.
