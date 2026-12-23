## Reference games

- **Shattered Pixel Dungeon** (`filterBadgesWithoutPrerequisites` and `VICTORY_ALL_CLASSES` in `Badges.java`; `unlockMsg` in `HeroClass.java`): the list of badges left hides the ones whose first step is not done, one badge is for winning with every class, and a class says how it is opened. Borrowed: what is far off is not named, and winning with another class is its own reason to play. Rejected: its badges for dying in every way (`DEATH_FROM_ALL`). They are a joke in a list one opens, and a poor thing to be sent after.
- **DCSS** (`newgame.cc`, the recommended character and the jobs a species goes well with): it recommends what works and forbids only a few pairs that cannot work (`_banned_combination` in `ng-restr.cc`). Borrowed: the page names an oficio and the window opens on it, and the player's own stays picked.
- **Brogue CE** (`featTable`, read out in `gameOver` in `RogueMain.c`): one character for everybody, so nothing to take for oficios. What it has left to do is in its feats, read after the end.
- **Don't Starve Together** (wiki: Skill Tree; `docs/REFERENCE_DST.md` "Skill trees"): each character has things of its own that keep a player trying another. Borrowed: say in one line what this one can do that no other can. Rejected: progress per character, which would punish whoever changes.

## Decisions

- **The turn is an id in the profile**, not a number over a list. The list changes with every win, with every cay seen and between versions; a fixed order (endings, a way off, keepsakes, a way off again) does not. An id this version does not know starts the round over.
- **It moves when the run closes**, once, and every page reads it: the summary, the title and the libreta of the next run say the same thing. Host and client in two windows of one computer close the same run in one profile, and a guest cut off closes it before the host does, so the profile keeps which run moved it last (`goal_run`).
- **The run that met somebody first is a number, not an amount**: where the profiles of two windows are put together, every count adds up and this one keeps the later (`PerfilMerge`).
- **While something begun is named the turn waits.** "2 de 3" is always worth more than something new, and what was waiting should not lose its place for it.
- **Comes last, not never.** The Finales page lists all six and how they are reached, for whoever wants them. Naming *Devuelto* when it is the last one left is right: by then it is a thing to finish.
- **The lone landing says "por tu cuenta", not "sin nadie más".** Read by three friends who had just landed together, "Llega sin nadie más." asked to be rid of the other two. The hint now names a run made without friends or people from the cays, which is the way to reach it that loses nobody.
- **`comes_unasked` is data of the keepsake.** The medal and the feather come with a bad moment by themselves. Before a landing the medal stays, since a beginner falls a lot and it is good news to them.
- **Met counts as half way, for three runs.** For ever would name one person every run until they land, and a companion who does not come up again would block the rest. The three runs are the ones in which the player remembers.
- **Hiding Yusnavy until he is met was rejected.** A name to look for is a reason to go. The hint now says who he is and where.
- **What always stands is read from the data** (`guaranteed` and a chance of 1, or on the island's own list of ways off). No second list to keep.
- **The oficio has a row, not a turn.** In the turns it would come up once in ten runs. It stands beside "Sales de Pescador.", where the question comes up, and the plate stays for the goal.
- **Its lines are handwritten, one per oficio,** built on the craft only that oficio knows. The Recomendado knows none, so his is a joke: he was called to a meeting.
- **The window opens on the one named and picks nothing.** One press takes it, one goes back.
- **Solo** is the main case, since only a lone player's summary has "Tu oficio". In a party each one reads the line by the oficio they have just played, and picks in the lobby.
- **No difficulty number moves.**

## Risks

- A long run of begun things keeps the same goal for some runs. That is what "furthest along" has meant since `lo-ganado`, and the count in it moves.
- A new oficio without its line says nothing. `test_algo_que_querer.gd` asks every oficio for one in both languages.
