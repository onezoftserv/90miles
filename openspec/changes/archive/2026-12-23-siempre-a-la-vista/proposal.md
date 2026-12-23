## Why

A second look at what a player sees between runs (2026-12-23): 16 more runs played in both languages, the summary of each read as a player reads it. The page answers "what did I gain" and mostly hides the answer to "why again":

- The line that says what to try next was the last of a list that scrolls. On four of the six summaries of a newcomer it was off the page or cut through the middle, and always when the run had won something. "Otra vez" is in focus and skips the title, the only other screen that says it.
- The press that closes the landing card is the press that starts the next run. The prizes come out one by one for up to 2.6 seconds and the buttons took presses after 0.8, so whoever pressed in rhythm began run 2 having seen one prize of seven from their first landing.
- After a few landings four of the five lines were the same words every run ("Final: Solo. Llevas 1 de 6.", "Nivel 0"), so nobody reads down to the one that changed.
- The page says "gástalos en Recuerdos" and "escógelo en Tu oficio", and none of those buttons shows that there is something in it. The title does that for Recuerdos already.

## What Changes

- **The goal has a place of its own**, a dark plate with a flag between the list and the buttons, as on the title. It is there whatever the list holds, in two rows at most, and there is no plate with nothing left to win. The list gives up the room.
- **A press while the prizes still come shows them all**, and the buttons wait their 0.8 s again. Nothing starts under the fade that a death or a landing ends on: the wait and the prizes begin when the picture clears. The mouse wheel moves the list from the first moment.
- **The list says only what is worth reading**: an ending read before is not named again (the card has just shown it, and Finales counts them), and a level that was 0 and is 0 says nothing. With nothing to say, the heading goes too.
- **A button with something new behind it has the "!" badge**: Recuerdos while something won has not been looked at or the points buy something, Tu oficio and Tu pinta after a run that opened one, until their window opens.

## Impact

- Specs: `endings-progression` "The closest thing to win", "No skipping the summary", "Endings seen"; `ui-shell` "News on the summary's buttons".
- Code: `summary_screen.gd` and its scene, `puntos.gd` (`can_spend`).
- No rule, number, saved value or message between players changes. Exactly 1 player offline and a party are the same, each on their own profile.
