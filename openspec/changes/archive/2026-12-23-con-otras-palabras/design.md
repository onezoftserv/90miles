## Context

`tools/text/voices.py` reads the bot's runs and lists what each profile heard again. With the profile remembering what it heard, the lists with many lines stopped repeating; what is left are the short ones. The lists here are the ones a player hears most in a run divided by how many lines they hold.

## Decisions

- **D1. A favour is asked whole, each time.** A second way of asking is another entry of the same state with the same priority and conditions, and `nadie-empieza-de-cero` already plays the one a player has not heard. It has to stand alone: what is needed, how many, where, and what the player gets. `test_con_otras_palabras.gd` holds each way to the words it may not leave out, so a joke can never cost the player the information.
- **D2. The first way stays first.** A new profile hears the ask as it was written and tuned for the first ten minutes. The others wait for the second and third runs.
- **D3. Two short lines where the first had three.** Somebody hearing it for the second time wants the joke and the number. The new ways are one to three lines.
- **D4. A meal does not say "full".** A bite of sea grapes gives five points out of a hundred, and one coconut a third of a flask. The badge may still say "Tiene hambre", so the thanks speak of the food and never of a full belly or a full flask; those have their own lines.
- **D5. A refusal names all three reasons.** Raw, spoiled and unknown food are refused with the same state, and "cook it first" is bad advice for two of them.
- **D6. A warning is a warning.** Tania's lines for the patrol boat say that it is coming, or that it is not, before the joke. The state also plays when the boat is in sight, so no line says that nobody can hear it.

## Reference games

- Don't Starve Together (wiki "Quotes" pages, for how lines are arranged, as noted in `meter-voices`): several things a character says about the same meal, chosen by chance. Borrowed: many ways for a daily act. Rejected: the chance, which repeats; ours go in turn and remember.
- Shattered Pixel Dungeon (`Ghost.java`, `Wandmaker.java`, noted in `te-conozco` and `la-nasa`): the quest giver has one text to ask and one to remind. Borrowed: the ask and the reminder are two texts. Rejected: one wording for every run.
- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): several entries under one key. Borrowed: the shape, which our states already had.
- Brogue CE: its captives ask in one line. Nothing to borrow.

No code or text was taken from any of them.

## Risks

- A player may skip a second way of asking, sure they know it. That is why the ask never changes and the marker over the giver's head is the same.
