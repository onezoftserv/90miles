## Context

`SmokeSigns` borrowed three things of the raft arrow's: where the line to somebody leaves the band, the slide along the edge, and the band itself.

## Reference games

- **Don't Starve Together** (from the project's own study, as the `teammate-pointers` design has it; no wiki page opened for this): a friend out of view is a marker at the very edge of the screen. Borrowed: at the edge, not near the middle.
- **Shattered Pixel Dungeon**: `ui/TargetHealthIndicator.java` and the boss's bar keep to the screen's edge or to the thing itself, never between the two. Borrowed: the same reason.
- **Brogue CE** and **DCSS** show the whole level or centre it on demand; they have no sign for what is out of view.

## Decisions

1. **A band of its own.** Moving the raft arrow's up would set that arrow and the friends' names against the meters and the friends' windows, which it was drawn to clear. Only the tall sign needs the room.
2. **From 48 px down**: the goal's row ends at 43, and a sign there ends at 102, over a bubble of four rows. With large letters four rows reach 20 px higher, into the sign; there it starts beside where they would stand (`LARGE_WORDS`), words or no words, so that it still does not move for them.
3. **It still slides for a window**, but not for the player's own words unless they are longer than that.

## Risks

- In the corners the meters and the friends are taller than 48 px; there it slides down beside them, to about where it stood before.
