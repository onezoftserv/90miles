## Reference games

- **Shattered Pixel Dungeon**: `FloatingText.java` keeps the lines over one body apart (`push`), and `Toolbar` and `GameLog` have a place each that nothing else enters. Borrowed: whoever comes second moves.
- **Brogue CE** and **DCSS** write in rows of a console where nothing overlaps; nothing to take.
- **Don't Starve Together**: its announcements and the talker's words have fixed places, high and over the head (`docs/REFERENCE_DST.md`); nothing taken.

## Decisions

1. **The strip moves, not the note.** The note's place is the same ashore and at sea, and the crossing's windows already move for the drift gauge. A note under the line would lie over the raft and what is said on it.
2. **Numbers go under the feet** when there is no room over the words: at sea a line of speech, the crossing's line, its strip and the clock fill the sky over the raft. Only with words there too do they stay on the body, as before.
3. **The arrow waits** as it does for every window (`SiteArrow.avoid`); a line of speech lasts a few seconds.
4. **Counted as drawn.** The engine breaks rows by the Unicode rules, which never open a row with a full stop, a comma, a mark or a closing bracket, even after a space. `HudStyle.words_of` now says the same, so every window that measures itself with it gets it.

## Solo

Every test is one offline player, at sea or ashore.
