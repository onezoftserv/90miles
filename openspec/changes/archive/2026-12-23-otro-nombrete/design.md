## Reference games

- **DCSS** (`player_title` and `special_conduct_title` in `skills.cc`): the title follows the best skill and how it was played, so the same way of playing is always called the same. Rejected here: our players see one summary after another, and the joke is only good the first time.
- **Shattered Pixel Dungeon** (`Badges.java`): a badge is told once and never again. Borrowed: what was told goes to the back. Rejected: that it is told no more; a nickname comes back when the others have been read.
- **Brogue CE** (`gameOver` in `RogueMain.c`): one line, the killer and the depth. Nothing taken.
- **Don't Starve Together**: `los-nombretes` looked for titles at the end of a game on its wiki and found none. Nothing borrowed.

## Decisions

- **What was read counts before how far past the mark.** The other order only moves the problem: who drinks thirty coconuts drinks thirty in the next run too. Between two nicknames equally unread, the one gone farthest past still goes first, to whoever went farthest.
- **The host's reading decides for everybody**, with the list that `ese-ya-me-lo-se` already sends, so every screen agrees and there is no new message.
- **Only for something they did.** A new nickname for nothing in particular does not go before an old one that was earned: whoever did something past a mark never reads that nobody saw them do a thing. With friends that needs a look ahead: the first pick must not take the only one a friend has when another of their own would do. With four players and 35 rows that is a few hundred steps, once a run.
- **More than one nickname for the same deed**, in place of more deeds only, because coconuts and crafts are what a run is made of, alone or not. Each has its own mark; one of them is low.
- **Three deeds that need nobody else.** The rest of the ideas (naps, miles swum, animals killed) say less in one line or are already on the summary.
- **Guards count once an alert for each player** (once a pass, for a boat that only passes by): the boat's light, the water and the squad's soldiers alike. Counted at every look, a friend who stays in the light while the boat holds another one would be "seen" every two seconds.
- **A snare's catch is no fish.** It is a hutía or a crab from the sand, and both fishing lines say "out of the water".
- **A run gone on with tells everybody what each had done.** The counts were in the kept run and reached the host only, so the two screens dealt different nicknames.
- **The new deeds go last in the enum**: a deed's number is in the wire row and in kept runs. A run kept before this version has fewer counts, and the rest are none.
- **Solo** is the same rule with a party of one.
- **No difficulty number moves.** The marks are only what makes a thing worth telling.

## Measured

Deeds in a run by the bot alone (31 runs, three ways to play), from the least to the most: coconuts 6 to 41, crafts 2 to 16, bites 0 to 14, meals 1 to 12, falls into the sea 0 to 3, guards 0 to 1, fish 0 to 2. People read, fish, heal and are seen more than the bot does.

## Risks

- About 275 lines take turns now and the profile remembers the last 320 (`test_la_misma_piedra.gd` counts them).
