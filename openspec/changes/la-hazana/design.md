# Design: la-hazana

## References

- **Don't Starve Together** (wiki "Deerclops", "Bee Queen"; mirror `prefabs/deerclops.lua` dropping its eyeball, `components/worldsettingstimer.lua` boss respawns): a boss kill marks the world with a trophy everyone sees. Borrowed: the feat leaves a mark the party shares. Rejected: trophies as items (the libreta is our record).
- **DCSS** `notes.cc` `take_note` (`NOTE_DEFEAT_MONSTER` for uniques) and the morgue's notes: the game writes a line when you kill a unique. Borrowed: an automatic note on a notable kill.
- **Brogue CE** `Recordings.c` and the "Killed by"/achievement messages (`messageWithColor` on a unique's death): borrowed the idea that only notable kills get a line.
- **Shattered Pixel Dungeon** `journal/Notes.java` and `Badges.java` (`validateBossSlain`): a boss kill is recorded. Borrowed: boss kills recorded.

## Decisions

- Keyed by `kill_<id>`, `drive_off_<id>`, `break_<id>`, so new feats are data: a line in `feat_lines.tres`.
- The host tells, every peer writes: the libreta is local, and a client cannot know about a kill it did not see unless told.
