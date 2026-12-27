## Context

`screen_diary.tscn` (`habla-claro`) plays runs on one profile and writes down every text with its second. Four profiles played three runs each, two in Spanish and two in English, with the six trades nobody had read (`--oficios`, new here). Seven readers read them, and two more tried to refute each find against the code: of 36, 23 held. A few of those are mended by other changes of the same days (the thought of a fire in the rain by `lo-que-hay-aqui`, Yoyo's goodbye by `segunda-lectura`), two are left as they are (see Risks), and the rest are here. Three readers and two judges read the new words before they went in, and sixteen were written again.

## Decisions

- **D1. The prize is skipped, not the notice.** `Practica.news_line` asks `PracticaTuning.gives_line` for the line of a player who held the course before: the level's other gift ("Caerte al agua te cansa menos"). Whoever holds the course by their trade is `DriftTuning.navigator_background_id`, the same field the current itself asks.
- **D2. "(no cabe)", two words.** "(cabían 6)" tells how much of it is useful; with nothing useful the number is a zero that reads as a fault of the game. Two words, so that the aside stays whole on a row (`HudStyle.words_of`), and shorter than what was there. Rejected: leaving the gain out, for then the row would say that aloe heals no health. "(full)" in English was rejected by a reader: "Thirst +15 (full)" says the opposite, and a starving player has no room with the bar at half. The raft has a pair of words of its own, "(ya entera)", for "Balsa +35 (no cabe)" says that the raft does not fit. What reaches everybody near (the maracas, the beer, the botija) is measured by whoever gains the most: `UseOutcome.useful_gains` read only the holder, while `changes_nothing` already read them all.
- **D3. Slogans for a whole run.** A run says a step of thirst, hunger, heat or energy three to six times, and the common lines have six ways or more of each. At a meter's step El Recomendado speaks only from his own list, so two were read three times each in one run. Five of the frequent steps and four of the others; the pick already takes the one least lately read. All of them formal, invented, and each about its own meter.
- **D4. No raft is a third way of the warning,** beside the raft tied (`a-su-hora`): the same two openings, and another end. It is asked when the warning is given, as the tied one is.
- **D5. The mended raft's news leaves the row.** A line cut before half of it was read waits and comes back whole (`en-la-mala`). `LandingWear` keeps the line it said, and takes it off, on show or waiting, once the raft has more points than it landed with.
- **D6. Words that hold for whoever reads them.** Where a hint is read by a Maestro with the compass in the bag and by a Pescador with nothing, it says "if you're missing". Ramón's first pages now name him, for the page is read again when he is known; a page without the name still says who it is about.
- **Solo.** `test_cada_loco_con_su_tema_solo.gd` runs with exactly 1 player, offline.

## Reference games

- **Don't Starve Together**: each character speaks the same facts in a voice of their own, with many lines for what happens often. Borrowed: more lines where a thing is said often, for the one who has a voice of his own.
- **Shattered Pixel Dungeon**: a dewdrop found at full health says in words that the health is full, and no number. Borrowed: the same, on the row, before the use.
- **Brogue CE** and **DCSS**: the messages speak to any character alike, and a run is not told by its trade; nothing to take.

From memory: no source or wiki page was read again for this one.

## Risks

- Two finds stay as they are: the calls of the sea keep one wording whoever reads them, a Músico too, and a song played alone lifts Ánimo as its card says.
- The runs were played by a bot, which talks to everybody and reads every sign; a person who reads less meets fewer of these.
