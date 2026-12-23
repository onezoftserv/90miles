## Reference games

- **Shattered Pixel Dungeon** (`utils/GLog.java`, read by `ui/GameLog.java`): what happened is a line of a log, so a danger pushes it up and never takes it away. Borrowed: it is still read. Rejected: the log itself; our strip has one row on purpose (`el-aviso-primero`).
- **Brogue CE** (`IO.c`, `displayMoreSign`) and **DCSS** (`message.cc`, `more`): the game stops until a message that matters is read. Rejected: the sea does not stop, and neither do friends.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, Morale): the character says aloud why their mind took a knock. Borrowed: no loss of Ánimo without its words.

## Decisions

1. **The danger still goes first.** Nothing changes in which line has the row.
2. **It waits only while it is not read**, counted in the crossing's own time, as the Strait's opening pages already do (`_hold_opening`). Read once, it is done.
3. **At most 20 s.** Later than that nobody links it to the "-20 Ánimo" they saw.
4. **On each screen by itself.** Two riders may read other calls (one is in the water), so each one's row waits for its own.
5. **Not for a joiner.** They get when it was settled, as before, and read no old line as new.

## Solo

With 1 player, offline, the same row; the test runs with one.
