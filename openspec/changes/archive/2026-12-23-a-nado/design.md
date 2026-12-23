## Reference games

- **Don't Starve Together** (wiki: "Hound", in `docs/REFERENCE_DST.md`): the character says that something is coming before it arrives. Borrowed: a danger is told with time to act. Rejected: leaving out from where and what to do.
- **Brogue CE** (`Movement.c`, `playerMoves`): asks before a step into a danger the player can already see. Borrowed: a wound the player could have avoided is announced first. Rejected: stopping them; at sea the row speaks and the swimmer decides.
- **Shattered Pixel Dungeon, DCSS**: no scrolling sea. Nothing borrowed.

## Decisions

- **Judged by the swimmer's own place**, not by the raft's course: only what will pass over them is called, and the call goes as soon as they are out of its lane. The side named is the nearer one with sea left on it.
- **The same rects that cut** (`CUT_SLACK_PX`, `beat_width_tiles`), so the call and the cut agree.
- **The same lead as aboard**: a rock when it shows, a waterspout 20 s ahead.
- **Anyone in the water reads them**, also with the raft still afloat beside them: the rock cuts them there too, and the climb handle says the rest.
- **The cutter does not find swimmers** (`CrossingCutter.shows`), so its line says to keep the head down, and nothing about rope.
- **Solo.** Each peer's row reads its own body; alone nothing differs.
