# Design

## Decisions
- **A list on the page there is, not a page more.** The foot already counted the people. The order of the lists is the order in which a player needs them: where, how, who.
- **The clue is the person's own**, as a way off's is (`untried_hint`). "Somebody on the reef" ten times over would be a wall. A clue tells what will be seen or heard, never the name, and works again as a wink when they are found.
- **Where, from the rules that stand people** (`NpcPlacement.rule_for`), asked for each cay of the journey, each variant and each stop. Written by hand it would be false the first time somebody moved. The reef may be the third, fourth or fifth stop, and Tito is only on the last of them, so the page gives the mile of that one.
- **"Puede haber", for everybody.** Some always stand there and some do one run in five. To tell them apart would need the odds of the companions' lot, the balseros' and the inspector's, and a player who goes and does not find them has been told nothing false.
- **A card is about somebody met once.** What a person says in their first greeting is on it. What they keep for a favour or a later night is not: Caridad's card says that they threw her out, and she says why. Counts of days, "this cay" and "some days" went, because a card is read from the title screen, years of runs later.
- **"Se han visto", not "lo viste".** It fits a man, a woman and three balseros with a broken motor.
- **A sheet of the figures, not the figures.** Dressing 25 people as the page opens takes 600 ms on a fast computer and seconds on a cheap phone. The sheet is written by a scene from the same looks, each colour the nearest of the master palette as in the postcards, and a test compares it with them, so a new haircut that is not on the sheet turns the test red with the command to run.
- **The dark shape is the figure in black**, as a keepsake's is (`RowPicture.is_shut`). A hat or a bun is a clue too.
- **"Gente", not "Gente conocida"**, so that its twenty-five cells fit after it on a phone.
- **The captain is on no list until he has met you.** Nobody is sent to be caught (`lo-que-te-falta`).

## Solo
The whole page is one player's own, offline. In co-op each peer reads its own profile, and nothing is sent.

## Reference games
- **Don't Starve Together** (wiki: "Scrapbook"): what is not met yet stands as a shape among what is. Borrowed: the shape. Rejected: learning in stages by examining.
- **Shattered Pixel Dungeon** (`journal/Bestiary.java`, `isSeen`, `encounterCount`; `windows/WndJournal.java`): each creature met has its text and how many times. Borrowed: how many times. Rejected: a number of kills; these are people.
- **DCSS** (`dgn-overview.cc`, `_get_unseen_branches`): a place not found yet is listed with where it may be. Borrowed, as in `lo-visto`: where to look, and not what is there.
- **Brogue CE** (`printDiscoveries`): what is unknown is listed with how often it turns up. Rejected: the odds.
