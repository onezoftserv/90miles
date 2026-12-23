# Between-runs review, 2026-12-22 and 23

Measured on 5dfaa39c and the mains of 2026-12-22. The question: does a player who just died or arrived see what they gained, what is new next time, and a reason to start again?

Method: careers. The run bot played up to twelve runs in a row on one profile, as five players: a novice, two novices who get better, a novice who never opens Recuerdos, and a practised player. After each run the real summary, Recuerdos page and profile were written down (logs in the project files, `between-runs/career-2026-12-22/`). Co-op was tried with real shells over the network, two to four players, with drops, crashes and rematches. Seven readers each looked from one side and a second set tried to refute every finding: 53 findings, 5 refuted, many corrected, and a good number the same thing seen from two sides.

The play-again review of the same day (`2026-12-22-play-again-review.md`) came first; what it fixed is not repeated here.

## Findings, worst first

| # | What happened | Fix |
| --- | --- | --- |
| 1 | No screen said how far a run got, nor that it was the farthest ever. A run that ended on the last island read like one that ended on the second | `hasta-donde-llegaste` |
| 2 | What a run won was small print under everyone's fates, with no picture and no word on what it was good for; with four players it was out of the frame | `el-premio-en-la-mano` |
| 3 | A keepsake just won stayed home unless the player first went and picked it on another page. The novice who never opens Recuerdos played eight runs with four keepsakes at home | `el-premio-en-la-mano` |
| 4 | Killing a shark opened Grandpa's knife one run late, and that night's summary told the player to go and kill a shark | `el-premio-en-la-mano` |
| 5 | "Nuevo oficio... Escógelo antes de zarpar" stood over a button that set out at once with the old one. From the second landing on, a win opened nothing | `antes-de-zarpar` |
| 6 | The goal for next time sent beginners after a shark or "otro final" when they had read none, changed before it could be tried, and was shown once and lost | `una-meta-a-tu-alcance`, `la-medalla-avisa` |
| 7 | The level line told whoever won that they got worse ("El mar no te conoce") and told whoever lost nothing of use | `una-meta-a-tu-alcance` |
| 8 | The Medalla saved the player's life without a word, and its card went on promising to do it again | `la-caridad-te-levanto` (found by another thread the same day), `la-medalla-avisa` |
| 9 | In co-op the host's "Otra vez" took everybody off their ending, their winnings and Recuerdos, and the button a client had under their thumb was the one that leaves the party | `al-bote` |
| 10 | Nothing on Recuerdos marked what was new or unspent, both pages opened on something locked, and the ticks, the scroll bar and the locked names could hardly be seen | `las-paginas-claras` |
| 11 | Nothing said there are other cays, ways off and people. The profile counted them and never showed them | `lo-visto` |
| 12 | A friend whose connection dropped came back to the run without what they had learned, counted and written in it | `tu-parte-del-viaje` |
| 13 | A guest whose host's game crashed, or who left dead, got nothing for the evening, and nothing said that the host can open the run again | `aunque-se-caiga` |
| 14 | The feather, the knot and the piece of map worked and nobody could tell | `los-recuerdos-hablan` |
| 15 | The fifth landing read like the first, word for word, with no way past it | `otra-vez-de-este-lado` |
| 16 | A co-op summary could have been four runs played alone: nothing on who did what, nor on how many trips the group had made | the nicknames of another thread (`los-nombretes`, #563) for the first, `los-viajes-del-grupo` for the second |
| 17 | The libreta of eight runs in a row told almost the same trip: the worn raft and the night landing had two lines each, so every other run read the same one | `cada-cayo-su-linea` |
| 18 | 30 of 38 deaths were thirst or drowning, with two tips each: "so it won't happen again" said the same thing the next time it did | `la-misma-piedra` |
| 19 | Every run opens on who the player left on the shore. There were eight of those, picked by the seed alone: within eight runs, six players out of ten read the same one twice in a row | `cada-viaje-su-promesa` |
| 20 | Friends who play an evening together heard the same jokes at the end two runs later. A friend's row said "so it won't happen to you again" about something that never happened to the reader, and whoever drowned while the others landed was told it was their first landing | `ese-ya-me-lo-se` |
| 21 | Going on with a co-op run left for another day, only the host knew who had left it for good: the others had a row fewer on the summary and could be shown another ending | `quien-ya-no-viene` |
| 22 | The last boost was bought between runs 3 and 5. From then on the points a run banked bought nothing, and the bank stayed at 12 for good | `la-balsa-con-nombre`: names for the raft and things to fly from its pole, for the fun of it |
| 23 | With the nicknames in, 17 of 20 solo summaries said the same one, "Vecindad del Cocotero": of the sixteen things counted a lone run did three | `otro-nombrete` |
| 24 | The run closed on a death 0.4 s after it, with the fade used between two islands: at sea, where there is no last stand, a player went from alive to the summary without seeing what got them. All four reference games keep the place in view | the animations thread's `de-una-pantalla-a-otra`, which was already redoing it; it takes the dark that closes round whoever fell last, tried here |

The log keeps more of each run since `la-bitacora-larga`, for the history page planned for v2.

## The fixes, read again

Before merging, four readers looked for faults in fixes 6 to 16 and four others tried to refute what they found, most of it by running it. 17 held and are repaired in the same changes. The worst: a guest whose host had crashed and who pressed "Volver a entrar", the button with the focus, lost the evening when nobody answered. Others paid a run's learning twice when it went on another day, told a rider who had died that their knot held, and called a landing the party made without the player their first.

Two more readers then went over `aunque-se-caiga` alone, the one that touches what a profile is paid, and tried to refute each other: 13 more cases, all real. The worst: the run was only written down once the guest said they were not going back, so closing the window lost it. It is written at once now, and if the same run is taken up again its end pays the difference. Two were left: points refunded between two crashes of one run, and a run that ends for real in one window while another window of the same profile is still counting it.

Three readers and two who tried to refute them went over the last three fixes, 17 to 19: 16 findings, 14 upheld, 12 different mistakes, all mended in the same changes. The worst: with two windows of the game open and everything read, the oldest line came back for ever; a run left for later on an island could come back with another line for it; and the tip that saves a coconut for the end did not say it takes a knife. The same day's main brought one more, in the count of what a run did for a guest who had lost the host.

A plain reconnect was then played through to the landing beside a friend who never left (`test_tu_parte_del_viaje_net.gd`), at the coordinator's asking. It found one island counted twice.

## Read again with the fixes in

Two more careers of eight and seven runs (three as a novice, then attentive), before and after `cada-cayo-su-linea`. Before: 48 libreta lines, 10 of them read twice. After: 42 lines, none twice. Every summary still has something new on it up to the seventh run. What was still the same on two pages was the tip, the joke over it and the raft's line, which is finding 18.

A last career, eight runs as a novice on the final set, on the main of the evening: eight losses, and eight different jokes, eight different tips, no libreta line twice, and another goal each time. Two runs ended the way the one before did, and those two said so ("Otra vez la misma piedra"). Playing it is what showed finding 19.

Then an evening with friends: three real games over the network, six runs in a row, with deaths on four cays, one landing with everybody and one where a friend drowned on the last crossing. What held up: every screen has the same promise on the shore and the same jokes; each friend's own row, tip and prizes come first on their own screen; the lobby counts the group's trips and its best mile; nobody was thrown off their summary. What did not is finding 20. The evening was then played again with that fixed, in Spanish and in English: 38 lines, no joke twice.

Three readers went over `ese-ya-me-lo-se` and three tried to refute them. Ten of the 24 new lines it had then were rewritten (four told a joke the game already had); ten more left with the page that said who did most, once the nicknames did that job. Of the code's faults, the worst was the first try at the landing: taking the count from whoever died on the way also took the keepsake it opens, against what `antes-de-zarpar` had decided. Finding 21, which was there before, came out of the same reading.

On the 23rd, with everything joined to the day's main, two careers of ten solo runs. Jokes, tips, promises and libreta lines did not repeat; the nickname did, which is finding 23. Three careers more, eight runs each, with that fixed: 24 summaries, no nickname twice on any profile. And one more evening of three friends and six runs over the network, on everything: over 90 lines on each screen, none read twice but the goal nobody had reached yet, and the same nicknames and jokes for everybody. Four readers went over `la-balsa-con-nombre` and four tried to refute them: 15 real faults, among them that a name bought with the lobby open reached the friends only after the page was closed, and that the raft's name stayed off a run gone on with. Two readers went over `otro-nombrete` and two tried to refute them: five faults and eleven lines. The worst: friends who went on with a run left for another day each read other nicknames, because what everybody had done before reached the host only.

## A second look, on the 23rd

With 24 findings mended, sixteen more solo runs were played on the result, eight as a newcomer and eight as somebody who lands, in both languages, and the pages of all of them read from five sides: as a beginner, as a veteran, for the layout, for the words, and against the four reference games. 43 findings, most of them small, checked one by one against the code and the pictures; one was refuted and eight said the same as another. What they add up to:

| # | What happened | Fix |
| --- | --- | --- |
| 25 | The line that says what to try next was the last of a list that scrolls: off the page or cut in half on four of a newcomer's six summaries, and always when the run had won something | `siempre-a-la-vista` |
| 26 | The press that closes the landing card also started the next run, 0.8 s later, with one of seven prizes shown | `siempre-a-la-vista` |
| 27 | Goals that ask for a loss: get caught, land with somebody missing, fall down. And a goal's turn depended on how many were left, so winning one put off the next for up to ten runs | `algo-que-querer` |
| 28 | Seven oficios are the most different thing a second run can have, and nothing ever offered another: eight landings of eight as the same one | `algo-que-querer` |
| 29 | "Experience" meant two opposite things. After a first landing: "+6 experience points", "Level 0 (was 2)", "Experience 0 of 8" | `cada-cosa-su-nombre` |
| 30 | With every boost bought the page stopped saying what a run brought, and that nothing more fitted: some 25 points lost without a word | `cada-cosa-su-nombre` |
| 31 | The record went silent for good at the first landing. Of eight, four were each the fastest so far and all eight said the same | `tu-mejor-viaje` |
| 32 | The promise a run opens on was answered on a landing and forgotten on a loss; being taken home from the last crossing was the only loss with no advice; two arrests in one run left one line behind them | `lo-prometido-es-deuda` |
| 33 | A tip that fails if done as it says (wood tied in a bundle does not mend a raft), jokes that claimed what the run did not know, notes about people that did not say who, and Spanish that took every player for a man | `cuentas-claras` |
| 34 | After nine runs, one way off of fifteen ever used and nobody met, and the game said so nowhere a player looks: that count stood under eighteen rows, six ways off read the same sentence, nothing said how many people there are, and a fork never told which cay still had another face | `lo-que-te-falta` |

These fixes were read again too, by a Cuban reader, an English one, two who read the code and one who held the specs and the tests against it: 47 points on the first six. Other readers tried to refute the 33 about the English, the code, the specs and the tests, and all held; the 14 about the Spanish had no second opinion but the author's. 46 are mended. One is left: the libreta's page about a capture at sea carries the mile of the cay behind it. The ones that mattered: the count of a group's landings read a field before anything had written it, so the lobby could never say "Ya llegaron 2 veces."; somebody met once stayed "just met" for good and froze the goal on one line; the turn moved before the ending just read was written down, so one goal could come twice running; and "Tu primera llegada con gente" was false for whoever had landed with friends. And whoever the American cutter caught read about the Cuban guard.

The seventh, `lo-que-te-falta`, had three readers and each of their 20 points another: one was a matter of taste and 19 are mended. The worst was in the code: the fork said "y no la has visto" of a face the player had stood on in that very run, which could happen in one run of two. Two of the hints gave away the name they were hiding, one read as a woman half drowned on the shore, and one sent the player after planks, which are no item, when what the cay holds is nails.

Joined to the redrawn menus (#585), the seven were read cold once more by three readers, and three others tried to refute them: 13 points, all of them real, all mended. The worst: on a phone the goal's plate took a fifth of the height the list had, so it stands at the foot beside the buttons there; a finger that dragged the list while the prizes came out moved nothing; and with two windows of the game open the goal could move twice in one run. Then the evening of three friends and six runs over the network was played again with everything in, in both languages, and every page read. One line was wrong: friends who had just landed together were told to try landing "sin nadie más". The hint now names a run of one's own.

And 24 more solo runs on the whole join, eight each by a learner, a novice and somebody who lands (that one in English): no joke, tip or libreta line twice on any profile, and another goal every run. What did come back every run was the end of the count of cays, "Y todavía queda mar por ver", even at 15 of 18. The counts of cays, ways off and people now change their words as they grow.

The last two came from another thread playing the pages by hand. A first run could bank one point while the cheapest boost costs two, and the page offered nothing for it: it now says what the cheapest one costs. And a keepsake just won, taken out of the bag in Recuerdos, still read "Ya va en tu bulto." on the way back.

## Forty runs in a row (2026-12-23)

After all of the above, three careers of forty runs each on one profile: one player who does not learn, one who does, and that one again in English. Four readers went through every page and each of their 23 points was checked against the code: 15 were real (`cuarenta-viajes`). The pull holds for twelve to sixteen runs. From there the prizes run out, which v2's daily run and challenges are for, but some of the wear was ours: the libreta's lines about the night came back every eight runs while others were never read, the goal named only the first way off each cay, eleven landings lowered the sea's help with one same sentence, and seven landings were seven equal rows in the logbook. A rule that stays: **pools that turn together have sizes with no common factor** (the raft's joke 8, the line on land 9, the line of landing often 5), or their lines come round arm in arm.

Six of those 120 runs stopped for ever. It was the test player only: its bag was full and it would not put anything down to pick up the last plank (mended in `bot-con-la-jaba-llena`).

## Looked at and left

- **A score with a ranked table**, prizes for time played or at random: the references have them and they do not fit a crossing with friends.
- **A tally of ways to die.** *Shattered Pixel Dungeon* gives badges for it. `docs/LORE.md` says the game never shows a death count, so ours does not.
- **What is left to win stays partly hidden**: hairs and hats are not named (`pelos-ganados`), and the page of cays says nothing of what no count gives away.
- **A wreck of the run before for the next one to find**: the reference games with bones have a long way down between one and the other, and here it would be the same beach every time.
- **A list of the people met**, beside the cays and the ways off. It would start thirty-five rows down; the number is there now, and the goals say where to find the ones who matter.
- **Advice picked by what the player was carrying.** A death with water in the bag may deserve another tip, but nobody has measured how often it happens.
- **A page at the start of a run that lists what came along.** The summary now says it before "Otra vez" and the title names the goal; one more card before playing was judged too much.

## Difficulty, for the Duet chat

Nothing here was tuned. These are twelve-run careers and not twenty seeds each, so read them as stories.

| Player | Landed | What ended the rest |
| --- | --- | --- |
| Novice, ten runs | 0 of 10 | thirst 3, drowning 6, El Viejo 1 |
| Novice who never opens Recuerdos, eight runs | 0 of 8 | drowning 4, thirst 2, animals 2 |
| Novice, eight runs, on the main of the evening (with `la-mano-del-mar`) | 0 of 8 | thirst 4, drowning 3, a raid crab 1 |
| Novice for three runs, then attentive, ten runs | 5 of 10 | thirst 4, drowning 1 |
| Novice for one run, then attentive, six runs | 4 of 6 | drowning 1, the tiger shark 1 |
| Attentive from the start, twelve runs | 10 of 12 | a raid crab, a hammerhead |
| Novice for three runs, then attentive, twice (eight and seven runs) | 4 of 8, 4 of 7 | thirst 4, drowning 1, El Viejo 1, a hammerhead 1 |
| The last 24, on the join of the 23rd: novice, eight runs | 0 of 8 | thirst 4, drowning 3, El Tigre 1 |
| Novice for three runs, then attentive, eight runs | 5 of 8 | thirst 2, lightning 1 |
| Attentive, eight runs | 5 of 8 | thirst 2, hunger 1 |

1. **The easing does not bring a novice home.** At level 8 with every boost the novice still drowned four times running. The same as the play-again review found; from run 5 on it is the water that ends them, not thirst. `la-mano-del-mar` (#525) answers part of it since: every level now takes something off the hits to the raft, and its own runs count 42 novices of 100 home with everything carried. The eight-run career after it still landed nobody, with one level more each run.
2. **Whoever has learned lands most nights**: the attentive runs of the three careers above landed 19 of 24, over the 65% written as the most for a veteran.
3. **The boosts are all bought by run 3 to 5**, for 15 points in all. What the points do after that is answered without touching difficulty (finding 22, about 90 points of names and flags). If the boosts themselves should last longer, their prices are in `puntos_tuning.tres`.
4. **Carried practice stops at level 2** by the third run, so from then on what a run taught does not carry. If that is meant, fine; the summary no longer says otherwise.
5. **The bot never floats a broken raft again**, though two pieces of driftwood do it (`a-flote`). Its drownings count a rescue nobody tried, so they say less about the sea than they seem to. The death tips name it now.
