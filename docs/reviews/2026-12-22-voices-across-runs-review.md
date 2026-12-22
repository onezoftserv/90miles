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

## Before and after

From the fifth run on, of a hundred lines:

| | heard in any earlier run | heard in the run just before |
| --- | --- | --- |
| before | 86 | 47 |
| with 1 and 4 | 81 | 40 |
| with 1 to 6 | 62 | 12 |
| with 1 to 7 | 57 | 8 |

Greetings went from 45 in the run just before to 0, and the small talk from 45 to 10. The first number cannot go to zero, because the lines are finite: a profile with twelve runs behind it has heard most of what a person can say. The second is what a player notices. The lines at sea (8) came after the last count and are not in it.

## Left as they are

- **The player's own meter lines are not remembered.** They are worked out from the run's seed on every screen, so nothing is sent; more lines were the cheaper cure.
- **Deaths, losses and the hurricane keep one line a person.** They are heard seldom, and that line is better known well than varied.
- **Nobody says how an earlier run ended.** A person knows the face and not the fate: the same Ramón cannot remember the player drowning.
- **Death one-liners, tips, the survivors' lines and the Experiencia lines** belong to the review of what makes a player start another run.
- **The order of the first run** is as it was written: a new profile hears what a new profile heard before.
