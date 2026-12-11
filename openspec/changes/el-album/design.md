# Design: el-album

## References

- **Don't Starve Together** (wiki pages "Scrapbook", "Examine", "Characters' quotes"): a scrapbook kept across worlds lists every creature met, and examining something for the first time gives the character's line about it. Borrowed: the per-machine album, the first-meeting line said by the character, a count of what is filled in. Rejected: a full page per creature with stats (our libreta already holds the handwritten apuntes), and quotes per character (we have one line per kind).
- DST script mirror (ideas only): `scrapbookscreen.lua` (pages by category, count of entries seen), `components/inspectable.lua` `GetDescription` (the line comes from the viewer), `components/talker.lua` (a line stays up for a time that grows with its length). Borrowed: the hold time grows with length (1.5 s + 1 s per 15 characters), so the owner's "speech is hard to read" gets lines held long enough.
- **Shattered Pixel Dungeon** `journal/Bestiary.java` `setSeen`, `countEncounter`, `isSeen`: a bestiary kept across games records seen and killed counts per monster class. Borrowed: seen, noted and killed lists kept in the profile, never reset.
- **Brogue CE** `Monsters.c` `monsterDetails`: the description of a monster grows with what you know of it. Borrowed: what you learned before changes the present (known notes watched in half the time). Rejected: stat text in the description.
- **DCSS** `describe.cc` `get_monster_db_desc`: one handwritten description per monster from a database. Borrowed: the line is data (`CreatureData`), not code.

## Decisions

- **Where it is kept.** `Perfil` already holds the libreta's carried note in `user://perfil.cfg`; the album is a new section of that file. The lists are `PackedStringArray`s of ids, loaded and saved with the rest.
- **Who says it.** `CoopSession.show_bubble(watcher, line, null, hold)` called locally: the bubble goes over the player who saw it on that player's own screen. Nothing is sent, so the keeper never touches the simulation.
- **When it looks.** Every 0.25 s, 7 tiles (inside the 9-tile apuntes sight), one line a second at most so a crowd does not stack bubbles.
- **The count.** `total_kinds()` counts creature kinds that have a sight line, so new kinds without one do not make the album look unfinished.

## HUD, text and animation patterns from this pass

The third pass adopted these DST patterns across its four changes: a white hit flash on a struck creature (0.12 s), a swing arc for every swing (a miss shows too), a death puff where a creature dies, a boss bar with a name and one line of what the boss is doing, the boss drawn larger, and lines held in proportion to their length.
