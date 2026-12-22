# Design: lo-ya-dicho

## References

Shattered Pixel Dungeon, Brogue CE and DCSS are single player and tell the player through a message log, which never repeats an entry on loading a save. Their clones were not available in this session, so no file is cited. Don't Starve Together (wiki page "Dedicated Server"): a player who comes back gets the world as it is, with no replay of what happened. Borrowed: state is sent, news is not.

## Decisions

1. **Send the time, do not guess it.** The host's crossing time goes with the state, as `CrossingFardo` already does. A "this is a snapshot" flag was rejected: the same state arrives by the snapshot and by the resync a second later.
2. **The note opens while the line shows** (3 s from the find). A slower connection than that loses the note on screen, not the find: the run still owes the wreck.
3. **Malformed values change nothing**, as for every other part of the play state.

## Left as they are

The sargassum's hold on the paddles, the troll's bites and the count of fish are the host's alone: clients get their effects (the position, the line's state), so they need no copy.
