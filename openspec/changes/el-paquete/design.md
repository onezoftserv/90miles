# Design

**Built from a commit, never from the working files.** The script exports a copy of the commit (`git archive`), so what a version number names is always the same game, and the checkout is not touched.

**Commit count, not a date or a hash.** It grows, fits in the title's corner and is the same on any machine. A commit that is not on main adds its hash, because two branches can have the same count. A shallow checkout is refused: it would count wrong.

**One file.** The game data is inside the .exe. With a second file beside it, opening the program straight from the zip fails, which is the first thing many people try.

**Text data files.** The run bot played seed 1 on the source and on the export: every run differed, and the log said the `hoyo` variant "could not set guaranteed_poi_ids". `ResourceFormatSaverBinary` stores a typed array inside a dictionary without its type, and a typed field refuses it. Converting each value again would fix that one case; not converting the files removes the difference, and all 90 lines of the bot's report came out equal. The program is also 0.7 MB smaller.

**Tested from outside.** The release program has no test code. An `override.cfg` beside a copy of it adds one more autoload, `player.gd`, read from the repository. It presses real keys, or mounts the manual test scenes. The two class lists differ, so `check.py` gives each test script the paths of the classes it uses.

**One known message.** At the end of a run the release engine logs "Attempt to disconnect a nonexistent connection ... tree_exiting", once for each node its spawner had. The editor's engine does not. The run is over and nothing of it stays, so the check lets that line pass and no other.

**The source and the builds.** The owner plays from the source and a friend from a zip. A version check on text alone would never let them play together, so a source copy leaves the decision to the stamp of messages and content. Two builds must be the same one.

**Reference games.** Not a mechanic. Shattered Pixel Dungeon and DCSS also put a build count beside the version (`appVersionCode`; `git describe` in `gen_ver.pl`); Don't Starve Together refuses a server of another version.
