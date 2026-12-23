## Context

`atencion-atencion` and `lo-que-trae-el-mar` gave each screen a way to pick, of a list of ways, the one its player has not read (`LineWays`, `CoopSession.way_of`), and `con-otros-ojos` did it for what a player says themselves (`OtrosOjos`). What they varied was chosen by reading the files. This change was chosen by reading the screen: `tests/manual/label_watch.tscn` played 21 runs, three profiles of seven runs each, and wrote down every label. From the fifth run on, 26% to 53% of the texts of five words or more had been on the screen in the run just before.

## Decisions

- **D1. An order read at a glance keeps one wording.** The fins, the rocks and the debris ahead, the side a swell or the cutter comes from, and the goals at the top of the screen are most of what repeats. They stay alike: a player acts on them in two seconds and must know them by their shape.
- **D2. A line that teaches still teaches.** The warning, the Gulf Stream's line, the jobs and the crabs' raid tell a player what to do. Each way gives the same instruction with the joke before it or after it, never instead of it.
- **D3. The hails go from nine to 27.** A pass shows three, and a run has up to three passes. With nine, every run had them all.
- **D4. The Straits' two pages are one text.** `opening_more` holds whole openings, and `fisherman_opening_more` the same ones as they read when the fisherman of channel 68 is coming, in the same order. A way is a number, so both pages come from one way, and the first page does not change if he does.
- **D5. The second time on one crossing counts.** A crossing keeps the way it chose of each line, or the words would change while they are read. Three rocks would then say one thing three times. The HUD counts the rocks, a swell knows how many came before it and the drift counts the times the course was taken up, and `LineWays` keeps a way for each.
- **D6. What the player says is theirs.** The smoke, the crabs and the gull go through `voz_propia.tres`, as the weather does.
- **D7. As many ways as a run asks for.** A second count, with every line of this change in place, still found the three ways of a rock's hit, of the Gulf Stream and of a swell in nearly every run: a run says each three to six times, so three ways are one run's worth. Those have six to nine now. What comes once a run keeps three.

## Reference games

`reference/` was not cloned here; these are what earlier changes noted from it.

- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): several texts for one event, drawn by chance. Borrowed: several texts. Rejected: chance, which repeats one of three lines a third of the time.
- Shattered Pixel Dungeon and Brogue CE (noted in `por-que-vinieron`): a mark and no words for what must be seen at once. Borrowed for D1: what must be read at a glance does not change its looks.
- Don't Starve Together (wiki *Hounds*, same note): the coming danger is announced always alike. Kept for the orders, rejected for the talk.

No code or text was taken from any of them.

## Risks

- A longer way could leave the row. `test_letra_entera.gd` lays out every one of them in the row's font, two rows at most.
- About ten more places a run in the 600 lines a profile remembers, on some hundred a run.
