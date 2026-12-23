## Reference games

- **DCSS** (`_getWeightedString` and `_getRandomisedStr` in `database.cc`): every spoken line is drawn at random from its pool, by weight, each time. It has far bigger pools and remembers nothing, so the same line can come twice in a row. Rejected here: our pools are small, handwritten, and read by friends sitting together.
- **Shattered Pixel Dungeon** (`readPage` in `Document.java`): a page read stays read, in the player's own file and not in the run's. Borrowed: what was read is remembered by whoever read it.
- **Brogue CE** (`gameOver` in `RogueMain.c`): the killer and the depth, the same words every time. Nothing taken.
- **Don't Starve Together** (wiki page "World Generation Screen", and our notes in `docs/REFERENCE_DST.md` "Loading-screen lines"): each player's screen shows its own line, and the group never reads one together. Rejected for the jokes: the summary is the moment when somebody reads one out loud. Kept for the tips, which are each player's own.

## Decisions

- **The host's reading decides for everybody.** One list is needed for every screen to agree, and friends who play together mostly keep the same host. The other way, sending every player's list to the host and joining them, needs a message from each one before the end, and a player who came late or dropped would change what the others read. A guest who has read a joke with somebody else may hear it again; they keep what they hear, so when they host or play alone it does not come back.
- **It goes out as the run starts**, or as it is gone on with another day, with the run seed, in the state that every joiner already gets. A run lasts long enough for the list to be old only if the host reads summaries in another window meanwhile, and then every screen is still the same.
- **The run seed still chooses where to start.** A run with nothing read says what it said before. From that line on, the first not read; when all were read, the one read longest ago.
- **One rule for everybody.** `la-misma-piedra` chose a lone player's joke after the summary was made and the others' while it was made. Now both are chosen while it is made, by the same function, and `speak_anew` only sees to the tip. **Solo** is the same rule with a party of one and nothing sent.
- **More jokes only where an evening uses them up.** Thirst and drowning end most runs, the raft is how most land, and two or more friends use one each. A creature's own two or three last longer than an evening.
- **"Pa' que no te pase a ti"** on a friend's row. Hiding the tip was the other choice, but the friend's death is often the first time a player hears of that danger. So it takes turns with the reader's own tips, one a cause, and what they learn from a friend's end they do not read again at their own.
- **A landing goes on counting for everybody aboard**, as `antes-de-zarpar` decided: whoever died on the way keeps the oficio's flag and whatever keepsake that landing opens (*Casete de son* for a Músico). Taking the count from them was tried here first and dropped, because it took the keepsake too. Only the words change: they did not arrive, their people did.
- **No difficulty number moves.**

## Risks

- The profile keeps the last 320 lines read, and about 240 take turns. Whoever adds a set of lines that take turns adds it to the count in `test_la_misma_piedra.gd`.
- A guest who has heard more jokes than the host reads some again. With ten lines for the usual ends and two for a creature's, that is a smaller thing than two screens that disagree.
