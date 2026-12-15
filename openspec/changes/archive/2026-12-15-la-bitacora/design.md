# Design: la-bitacora

## References

- **Shattered Pixel Dungeon** (`Rankings.java`, `Rankings.Record`, `RankingsScene`): keeps a table of past runs with depth, cause of death and a short description. Borrowed: a per-run line with where it ended and why. Rejected: the score and full hero snapshot (we have no score; the line stays one row).
- **DCSS** (`hiscores.cc`, `scorefile_entry`, `morgue` files): a rich entry per game and a morgue dump. Rejected as too much for a 640x360 page; the idea of a death cause string per entry is borrowed.
- **Brogue CE** (`saveHighScore` in `platformdependent.c`, `printHighScores` in `IO.c`): top-scores list with a one-line epitaph. Borrowed: the epitaph is a short phrase, not a paragraph.
- **Don't Starve Together** (wiki: Morgue): a list of past deaths with cause, days survived and character. Borrowed: days survived and cause on one line. Our own words and layout.

## Decisions

1. **Last 8 kept, 4 shown.** The page has room for four two-line entries in its third column; eight gives a later page (or a scroll) something to show without the file growing forever.
2. **Logged at close, by the local keeper.** `RecuerdosKeeper.close_run` already writes the profile once a run; the log rides the same save. The cause is the local player's label, so a client logs how its own run ended.
3. **Bounded on load.** A hand-edited file cannot crash the page: entries with wrong types are dropped, causes are cut at 40 characters, at most 8 read.
4. **Dim, don't label, a closed keepsake.** "(cerrado)" made the keepsake column ~250 px; with the boosts column and the description it ran past the panel (seen in the capture). Dimmed buttons keep the column at 184 px; the description still says how a closed one opens.
