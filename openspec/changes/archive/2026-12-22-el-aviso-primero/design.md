# Design

## The order
`CrossingHud` builds the list of dangers called now (`_calls`), each with when it was called and when it lands. `danger_line` picks: the newest call for `line_s` (3 s), then the soonest to land. A tie goes to the older call, which has had less time left to be read. Everything that is not a danger (the opening, the loudhailer, how a pass ended, the mat that holds the raft, the news) keeps its old order below.

Rejected:
- Soonest first, always. A fin called 5 s ahead under a squall 4 s away would never be seen before it struck.
- Two rows, one a danger. The row already grows to two for a long line, and two shouts at once are read as none.
- A queue that shows each call in turn. It tells you late, and at sea late is not at all.

The far line of a squall (30 s ahead) stays a 3 s news item and gives way to every call: it asks nothing yet. A sargassum mat does too: it costs time, not the raft. Played again, those two were what still covered a fin and a squall. A swimmer's crossing and a broken vessel have nothing to tie to, so "¡Amárrate!" is said once and leaves.

## The opening waits
The opening pages run on their own clock, which stands still while a danger has the row. It is a clock of the drawing alone. Somebody who joins late starts from the crossing's own time and does not get the opening again.

## Reference games
- Shattered Pixel Dungeon, `DangerIndicator`: enemies in view have a place of their own on the screen that no log line can take. Borrowed: the danger's place is the danger's. Its count of enemies is rejected, since what matters at sea is which side and when.
- Brogue CE, `message()` with `REQUIRE_ACKNOWLEDGMENT` (`IO.c`): what must be read stops the game until a key is pressed. Rejected, since ours runs in real time and in co-op; borrowed is that the call does not leave until it is answered, here by doing what it asks.
- DCSS, `MSGCH_DANGER` and `_check_more()` (`message.cc`): messages have channels, and danger is its own. Borrowed: dangers are sorted out from the rest by kind, not by where they come in the code.
- Don't Starve Together (wiki: Hound, Depths Worm): the warnings of an attack come closer together as it nears and nothing replaces them. Same idea: the last seconds belong to what is about to hit.
