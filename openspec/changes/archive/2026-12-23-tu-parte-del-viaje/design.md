## Reference games

- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "When a player disconnects"): the server keeps a leaver's character and gives it back. Borrowed: coming back costs nothing. Ours already did so with the body and the bag; this is the rest.
- **DCSS** (`files.cc`, `_restore_tagged_chunk` with `TAG_YOU` beside `TAG_LEVEL`): what belongs to the player is written apart from what belongs to the level. Borrowed: the split. The run is the host's, and the notebook is the player's.
- **Shattered Pixel Dungeon** (`journal/Journal.java`, `saveGlobal`, `loadGlobal`) and **Brogue CE** (one player, one file): what a player has come to know is written as it happens and not at the end of the run. Borrowed: written at each island, so a game that closes badly loses one island at most.

## Decisions

- **In the guest's profile, not in the host's file or on the wire.** It is theirs, only their game knows it, and the host cannot check it anyway. No new message, and nothing to trust.
- **By the run's seed.** It is what a run is known by already (`run_key`). Only the last run is kept: two unfinished runs with two groups at once is rare, and the profile stays small.
- **The parts are those of the solo save** (`RunSnapshot.KEPT`), read and written by the same functions, so a new thing kept in the libreta or the notes is kept here with no further work.
- **Put back when the run begins on their screen**, once the host has said which run it is, and never in a lobby.
- **The island they come back to is one visit.** Joining builds the island again and would count it twice, and a client also builds one before the host has said which the run is on: what that one counted is taken back when the host's arrives. If the party moved on meanwhile, the new island does count.
- **A dropped player still brings nothing twice.** `bring` (keepsakes, boosts, carried skills) stays for a new body; a body come back to is only watched (`watch`).
- **Solo**: there is no guest. A solo run and the host's own never read nor write it (`test_tu_parte_del_viaje.gd`), so a friend's run that is waiting survives an evening of solo play.
