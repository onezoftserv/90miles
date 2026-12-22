## Why

The run summary ends on one thing to try next. In ten runs of a player who has never landed, seven of those lines asked for something only a landing gives: "land as a musician", "get Yusnavy to land with you", or "another ending" to someone who has read none. A beginner whose best run is island 2 is told to go and kill a shark. The line is also shown once and gone: a player who comes back the next day finds a fixed sentence under the title.

The level's line works against the player too. After a loss it says "Nivel 1 (era 0). El mar te vio pasar." and not that the next run will be easier, which is what the level is. After a landing it reads like a punishment, and a player who has landed nine times in a row reads "El mar no te conoce" nine times. A friend who died on the way reads "llegaste".

And the most common death at sea has the saddest jokes. Two of its four lines are about nobody coming to look and the family's dreams going down.

## What Changes

- The thing to try next is one the player is near enough to try: each keepsake says from which island it is worth naming, and what asks for a landing waits for the first one. When nothing is in reach, the nearest is named. "Un final" for a player who has read none.
- The title keeps that line under the name of the game, from the first run on.
- A level gained says what gets easier next run. A landing is told with respect, and a player who has landed is not a stranger at level 0. A player who died before the landing reads that their people made it, in the log too. A client reads that on someone else's boat the owner's level rules.
- Nine death lines are new or rewritten (drowning, thirst, hunger, unknown), with the joke on the queue, the water and the mail and never on the loss.

## Impact

- Specs: `endings-progression`, `ui-shell`.
- Code: `recuerdos.gd`, `finales.gd`, `keepsake_data.gd` and five keepsakes' files, `experiencia_tuning.gd/.tres` (words only), `summary_screen.gd`, `recuerdos_screen.gd`, `title_screen.gd/.tscn`, `game_shell.gd`; `death_one_liners.tres`. No difficulty number changes.
