## Reference games

- **DCSS** (`database.cc`, `getSpeakString`, and the `dat/database` files): what is said is picked at random from a pool each time, with weights, so the same line can come twice running. Rejected here, as in `la-misma-piedra`: a page is read once an hour, and a repeat is noticed. Ours goes by what was read longest ago.
- **Shattered Pixel Dungeon** (`Rankings.java`, `Record`; `WndRanking.java`): each run kept has its date, its depth and its score, and the window its length. Borrowed: the length, because it is what tells two landings apart and the summary already makes a record of it. Rejected: the score, as before. With the longest title and from the hundredth run on, the length would push a row to two and leave runs out, so there it gives way.
- **Brogue CE** (`RogueMain.c`, `gameOver` and `victory`): one sentence for an end, and the numbers beside it. Borrowed for the medal: what happened is said in one line, by the death it belongs to.
- **Don't Starve Together** (wiki, "Life Giving Amulet/DST"; our notes in `docs/REFERENCE_DST.md`): whoever comes back by the amulet does it with their own hands and sees it used up. Borrowed: the player knows that it worked and that it is spent. Ours works by itself, in the middle of a fight, so the summary says it again.

## Decisions

- **A line is due by when it was read, not by its kind.** While the night's lines are new they still go first, as today: a night arrival is worth saying. Once they have all been read they stand in the same queue as the stop's. In a count of the forty runs, a night line came back every eight or nine; now every sixteen or so, like the rest.
- **Pool sizes with no common factor (8, 9 and 5).** One more sentence costs less than remembering what stood beside what. A test holds it, so whoever adds a line to one of the three is told.
- **Its own line up to the tenth landing.** In forty runs the player who learned landed twenty-five times. Past ten nobody counts, and the pool says so.
- **A landing's level line is still without percentages** (`una-meta-a-tu-alcance`): the last word of a win is not a list of what it takes away. What changes is the sentence. By the landing and not by the level it leaves: whoever lands four times of five goes from 1 to 0 over and over, and a sentence for each level would have been the same one nearly every time (a second reader played four thousand careers on paper to show it). None says what the next run brings, because a guest's may be on somebody else's boat, where their level does not count.
- **The way off goes by a count of its own turns.** The goals come round in step with the runs, so a pick by the run's own number named the same three for ever. A hash of the number (the first try) names them all, but with two left it can name one four runs running. So the profile counts how many times each of the two goals has been in turn (among the lifetime counts it already keeps, not a new field), and that goes down the list. It is the same on the summary, the title and the libreta. The libreta reads it all through the run, so a way off used in it only gives up its own place.
- **The oficio follows the goal and not the other way round.** The goal is on the title and in the next libreta too. When the goal asks for no oficio, the dare goes on turning.
- **The medal's line only on one's own row.** `free_revive_spent` is known by the host and by its player; sending it to the rest would be a network message for a joke. The rest saw them get up. For the same reason a guest who dropped out after the medal was spent and came back does not read it: their new body was never told.
- **The medal's line says nothing of the death.** It laughs at the ration book, and stands after the joke of the cause.
- **"Te lo dije una vez y te lo digo otra"**, and not a new pool of advice. There are six tips for thirst because there are six things to do about it.
- **Solo**: everything here is for exactly one offline player, and the tests play it so; one test reads a friend's row.

## Looked at and left

Eight of the twenty-three finds were not mended, each checked against the code and the specs:

- Tips picked by where the player died: every drowning is at sea, and what helps against thirst at sea is done ashore.
- A promise kept coming back eighteen runs later: that run opens on it again, and it is that run's promise that is answered.
- No heading of what was won on a run that won nothing (`lo-ganado`).
- The mile of the cay behind for some who died at sea: they had gone in the water, reached the next cay and died there, and the mile is that cay's.
- The joke of being sent back told again: it has its own turn, and at most four runs in forty end so.
- The goal that names Yusnavy for three runs, the cutter's place on the strip, and the libreta's page about the bottle: as their changes decided.

## For the difficulty chat

Not touched. In these three careers the player who does not learn landed 11 of 40, and mostly died of thirst (12) and drowning, with the sea's help at 6 to 8; the one who learns landed about four of five from the sixth run on, with no help left. The prizes run out by run 16 or so for both, which is what v2's daily run and challenges are for.
