# Design

## Decisions
- **One clock for what waited.** `la-ola-manda` gave the wave's landing as the time of the lines that are said once, so that they kept their 3 s. The calls that ask for something (a rock, a fin, a squall, the cutter, a waterspout) kept their own time, and the row's rule is that the newest has it. With several made in the same three seconds, "newest" says nothing about which is pressing. Now all of them are called as the wave lands, what is said once goes first, as before, and then what hits first. One that waited has not been read at all, so it keeps its own 3 s before a danger called after the wave may take the row, and what asks for something takes the row itself only from a danger that leaves it time. What is said once leaves that danger its last 1.5 s, as `la-ola-manda` has it.
- **Only the reading moves.** When a rock hits and when a fin strikes are the plan's, and a danger called clear of any wave is read at once, as ever, but for the 3 s of one that waited and hits before it.
- **The hole waits by not being counted.** The row knows how many holes it has told. While the viewer swims that number stands still, so a hole that opens then is news as they climb aboard, and one that somebody else plugged meanwhile is none. One whose line still waited for the wave that swept them off, or was cut short by it, goes back to untold.
- **Seen is what the row said.** The encounter's line already counts its time on the row (`LineTurn`). If it never had any, how it went is not told either, and jokes about what floats by are free again.
- **The plan knows whether a squall comes.** A motor or a tow shortens the crossing and its beats stay where they were, so a squall may stand after the end. And one that was falling as they put to sea hits in the first seconds, so by the time the page can be read it may be behind them: only one still to come is named. Every peer has the plan, so nothing is asked of the host. By the same plan the last patrol may stay in port, when the squall leaves it no room, and then the word that it stays there has its page's time. Pages with no squall keep each way's own voice.
- **"Rain or shine", and no reason given.** The other choice was to keep the cutter out of the downpour. The Strait has its squall and its last pass at fixed places near each other, and moving them is a change to the finale for the sake of a sentence.

## Solo
Every one of these is the lone player's first: nobody else reads the row for them.

## Reference games
- Don't Starve Together (wiki: "Hound/DST", "Waves"; `docs/REFERENCE_DST.md`): what is about to hit has the end of the warning. Borrowed in `la-ola-manda`, and carried on here to what comes behind the wave.
- DCSS orders messages by channel and shows danger first (`mpr`, `MSGCH_DANGER`). Borrowed: of several, the pressing one.
- Brogue CE stops travel and search with a message on what came into view (`disturbed`), only for what the player can see. Borrowed: what was not seen does not leave.
- Shattered Pixel Dungeon keeps a log that can be read later (`GLog`). Rejected again: the sea's row is one line.
