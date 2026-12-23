# Voices across runs review, 2026-12-22

The question: what does somebody on their fifth to tenth run hear again word for word, who has nothing new to say, and who takes no notice of what just happened? Method: `python3 -I tools/text/voices.py --godot godot` plays a bot through whole runs with a profile that lives on from one run to the next (4 profiles of 12 runs, 48 runs), writes down every line a person says, and counts which of them this profile had heard before. A run holds about 80 lines. Each fix below is an OpenSpec change of that name.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Every list of lines starts at its first line in every run, so the first line of each person is heard always and the last ones never: from the fifth run on, 86 lines in a hundred were old and 47 had been heard in the run just before | `nadie-empieza-de-cero`: the profile keeps what was heard, and a list starts at what was not |
| 2 | Only eight people know a player from another run; the other seventeen introduce themselves again each time, with the same words | `otra-vez-tu`: everybody knows a face, in three ways each |
| 3 | Nobody mentions a death, a companion lost, a broken raft, a night in the guard's hands, a squall or the island they stand on | `se-corrio-la-bola`: a line on each for each person who could know, said once a run, and companions say it without being asked |
| 4 | About 115 lines ended on the sad fact and stayed there (the owner's note of the same day: people who laugh at their problems) | `reirse-de-to` |
| 5 | Seven favours are asked with one wording, a meal is thanked in two, and Ramón says nothing about food once he joins | `con-otras-palabras` |
| 6 | Companions cross the Strait side by side and never say a word to each other | `hablando-se-entiende`: an exchange for each of the 45 pairs |
| 7 | After all that, what still repeats is the news of every run (rain, fog, heat, a capture, the kind of island), the player's own three lines per meter and the traders' one-line answers; and the companions praise a freighter among the yachts, where there is none | `no-me-repito` |
| 8 | The companions make all five or six crossings seated beside the player and never open their mouths: not for a shark, a wave, a rider in the water or Florida on the horizon | `se-habla-a-bordo`: twenty short lines each, said when nothing needs the riders' eyes |
| 9 | The player's own character says one sentence for the kind of island, each level of the norte, each step of the last tide, and a squall that comes three or four times a run, over their own head, where it is surest to be read | `con-otros-ojos`: two or three other ways for each, 85 lines |
| 10 | The coast guard is on every island of every run and says one sentence for each thing; and in co-op a boat that has just caught a teammate leaves saying that nobody was found | `atencion-atencion`: 96 lines, each screen shows one its player has not read, and a boat with somebody aboard has words of its own |
| 11 | Who and what is met at sea (castaway, turtle, dolphins, the other raft, the bale, what floats by, channel 68, the bottle) has one line each, five crossings a run | `lo-que-trae-el-mar`: 62 lines, three ways each and six papers in the bottle |
| 12 | What the party itself did (a shark beaten, the guard's dinghy taken, a wedding stayed for, a neighbour robbed) is what makes one run unlike the last, and the friends who travel along talk about the heat | `lo-que-hicimos`: fifteen deeds, a line for each of the ten companions, and one voice a topic on each island |
| 13 | The people ashore shout one sentence for each thing (come here, stop, thief, run), and the quarrel over the washing-machine motor is the same seven lines in every run that has it | `a-grito-limpio`: two or three ways for each of 29 shouts and two more quarrels, 70 lines |
| 14 | On the screen of a returning player nine cutter calls, what each crossing opens with, the far smoke, the crabs' raid and the gull come back in every run | `con-mas-cuento`: 27 cutter calls and more ways for the rest, 86 lines |
| 15 | The ending is the same five pages on every landing: 14 landings, 14 times | `cada-llegada-su-cuento`: a second and a third telling of the six endings and a second page for each person in them, 198 lines |
| 16 | Being caught is one long scene read with the hands off the keys, and Captain Rodríguez and Lieutenant Delgado have one script each | `otra-planilla`: a second or a third way for every part of both scenes, 84 lines |
| 17 | The logbook writes about people met in earlier runs as strangers, and has eight promises, four lines for a stop and one sentence for a feat | `otra-vez-en-la-libreta`: three lines for each of 16 old acquaintances, 16 promises, eight lines a stop, three ways for each feat, 111 lines |
| 18 | What a body says of the sun, thirst, tiredness and its wounds is picked by the run's seed, so a third of it was also read in the run before; and a second burn in one run is said in the very same words | `el-cuerpo-no-se-repite`: each set goes on where the last run left it, by the host's profile, and 67 more lines |
| 19 | With all that in place, a count of 21 runs still finds a few lines in two runs running: the norte coming in, lightning close by, far smoke, a squall far off, the sargassum, what sinks, the gull's tip; and the ropes begin every crossing with the same words | `disco-rayao`: 35 lines, six ways for what a run says more than once |

## Before and after

From the fifth run on, of a hundred lines:

| | heard in any earlier run | heard in the run just before |
| --- | --- | --- |
| before | 86 | 47 |
| with 1 and 4 | 81 | 40 |
| with 1 to 6 | 62 | 12 |
| with 1 to 7 | 57 | 8 |

Greetings went from 45 in the run just before to 0, and the small talk from 45 to 10. The first number cannot go to zero, because the lines are finite: a profile with twelve runs behind it has heard most of what a person can say. The second is what a player notices. The count is of what people ashore say, so 8 to 11 are not in it; 12, 13, 16 and 17 came later too.

Findings 14 and 15 come from another count: every text on the screen (`game/tests/manual/label_watch.tscn`) for three players over seven runs each. Of the texts of five words or more, between 25 and 53 in a hundred had also been read in the run just before. Most of those are goals, jobs and orders, which are better known well than varied; the two findings are what was talk.

The same count was made three times more, with findings 9 to 17 in place, then with 18 and then with 19 (21 runs each time). Of those texts, in a hundred:

| | read in the run just before | the lowest and the highest run |
| --- | --- | --- |
| before 9 | 39 | 26 to 54 |
| with 9 to 17 | 30 | 19 to 39 |
| with 9 to 18 | 23 | 13 to 32 |
| with 9 to 19 | 18 | 11 to 25 |

The crossing's row went from 68 to 43, 32 and 24, the bubbles over a head from 20 to 10 and 2 (findings 18 and 19), and the ending's pages from 42 to none. What is left is orders (rocks, fins, swells, the cutter's side), the goals, nearly all of them the same on purpose, and a third of the notices: a skill gained, a route, what the island holds.

## Left as they are

- **Deaths, losses and the hurricane keep one line a person.** They are heard seldom, and that line is better known well than varied.
- **Nobody says how an earlier run ended.** A person knows the face and not the fate: the same Ramón cannot remember the player drowning.
- **Death one-liners, tips, the survivors' lines and the Experiencia lines** belong to the review of what makes a player start another run.
- **Orders read at a glance** (fins, rocks, squalls, the cutter's side) keep one wording: a player who has to read them has already hit the rock.
- **The first way of every list is the plain one**, so a new player still gets the clearest sentence.
- **The order of the first run** is as it was written: a new profile hears what a new profile heard before.
