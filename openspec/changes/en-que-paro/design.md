## Context

`JourneyStrip` (`hasta-donde-llegaste`) drew its strip with a dozen rectangles. `SummaryRow` was three labels. `SummaryScreen` built its headings, prizes and pages as labels one under another. The page has 640×360 pixels for up to four fates, eight prizes, five lines about the next run and six pages of the libreta.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndRanking.java` opens a finished run on `HeroSprite.avatar`, the hero as they were dressed, with rows of label and value under it (`statSlot`). Borrowed: the player's own figure beside their fate. Rejected: a tab for each part (statistics, talents, bag, badges); ours is one page that scrolls, because the prizes and what is next are the reason to stay on it.
- **Brogue CE**: `RogueMain.c` (`gameOver`) says it in one line, "Killed by a goblin on depth 3", and then the feats won, each with what it was for. We already do the same with words; what killed you is now also seen.
- **DCSS**: `end.cc` (`end_game`) puts one picture beside its goodbye, a gravestone or the dungeon's door. Borrowed: a run's end has a picture that tells it before the words do. Rejected: the grave. Ours shows what did it, not where one lies (owner, 2026-12-22: "not too depressing").
- **Don't Starve Together** (wiki page "Morgue"): a list of past lives with the days each lasted, who died, as a portrait, and what of, in words. Borrowed: a portrait in the row of each death. The cause we show both ways.

## Decisions

1. **One picture for the ninety miles, not a drawing by code.** The night over Havana turns into the sun over Miami along the strip, so how far one got is also how late it is. What moves or changes (islands, raft, flag, wake) is drawn over it.
2. **To scale, as before.** The two beaches stand 46 px in from the strip's ends, so a mile is 5.2 px. The stops are the journey's own miles; `SummaryArt.problems` says so when the journey gets a seventh island and the sheet has six.
3. **An island not reached is a shape**, in the blue of what is far. It says "there was more" without a word.
4. **A creature's end is its own figure**, taken from its frames (`SummaryArt.figure_of`): an animal that hides is shown as it comes out. A new creature needs nothing here. The fourteen pictures are for what is no animal, and for the coast guard, who gets a cap.
5. **A player who was removed is a shadow**: their body is gone when the summary is made, and so is their look. A new field in the summary for it would be a rule changed for a drawing.
6. **The marks before the lines are found by the line**, not carried with it (`SummaryScreen.mark_of`): `won_lines` is read by tests and by other changes as words, and stays words.
7. **The list gives way.** The window's other parts have a fixed height, so the list's share is what the screen leaves, 200 px at the most as before.

## Risks

- The heads are drawn with the clothes' shader, one material each: four at the most.
