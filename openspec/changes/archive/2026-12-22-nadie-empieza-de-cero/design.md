## Context

`NpcTalk` (host) picks what a person says. It keeps, per run and per player, how many times each state played. `Conocidos` (te-conozco) already brings from the profile the people a player has met; `Perfil.read_lines` already keeps the libreta's lines read.

## Decisions

- **The profile keeps ids, the network carries numbers.** A line's id is up to 40 characters; 600 of them would be a 20 KB message. The client sends a 31-bit hash of each (2.4 KB) and a test proves that no two lines of the game share one.
- **600 lines, the last heard at the end.** About seven runs of talking to everybody. Past that the oldest is forgotten and may be said again, which is what we want.
- **Order, not chance.** Unheard first, in file order, then by how long ago. A random pick (as the death lines do) would repeat by luck, and a tester could not say what should play.
- **What the moment asks for wins.** Priority and conditions decide first, as today; only entries that say the same thing for the same reason take turns. So a new greeting can never hide "your son's photo".
- **It counts what was shown on this peer** (`NpcKeeper.heard`), kept when the run closes, like the people met. A run left halfway counts nothing, and a saved run keeps its list in the snapshot.
- **A claim nobody needs to trust.** A client that lies about what it heard changes the words it reads and nothing else, so the host only bounds the list.
- **Sequences stay whole.** A greeting told in order is a small scene; it plays from its first line. Varying it takes a second variant, not a shuffle.

## Reference games

- Shattered Pixel Dungeon (`journal/Journal.java` `saveGlobal`, `journal/Document.java` `isPageRead`): what the player has read is kept across runs, and an intro page is shown once ever. Borrowed: text memory belongs to the install, apart from the run.
- DCSS (`mon-speak.cc` `mons_speaks`, `database.cc` `getSpeakString`, `dat/database/monspeak.txt`): each speech is a weighted draw from a pool, with no memory. Rejected: a draw repeats by luck, and our pools are short.
- Brogue CE (`RogueMain.c` `saveHighScore`; monster flavor texts drawn at random in `Monsters.c`): only scores outlive a run. Rejected for talk, for the same reason.
- Don't Starve Together (wiki: "Crabby Hermit"): what she says follows what was done for her, and it does not start over on the next visit. Borrowed: talk moves on.

No code or text was taken from any of them.

## Risks

- Once every line of a pool was heard, they repeat again, evenly. The next changes add lines where the pools are thin; the census measures it.
