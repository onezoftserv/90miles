## MODIFIED Requirements

### Requirement: Another account of the store
The profile SHALL remember, as a short sum that says no name, the accounts whose logros these are. The first account that comes SHALL be remembered without asking, unless the libreta that Steam keeps for it and the one here never met: then "Two libretas that never met" asks, and that answer is this one. A profile with no run ended and no logro is nobody's: the account that is in SHALL take the place of the one remembered. When another one is ready at the title, and no other question stands there, the game SHALL ask once, with "Cancelar" and two answers, the focus on the second:

| | Español | English |
| --- | --- | --- |
| Question | ¿Son tuyos también? | Are they yours too? |
| Under it | En esta computadora hay logros y viajes de otra cuenta de Steam. Si son tuyos, se juntan con los de la cuenta abierta ahora, y eso no se deshace. Un «no» se cambia en Ajustes. | This computer has achievements and runs from another Steam account. If they're yours, they join those of the account that's open now, and that can't be undone. A "no" can be changed in Settings. |
| First answer | Son míos | They're mine |
| Second answer | No son míos | Not mine |

"Son míos" SHALL give that account everything won, then and later, and join the libreta that Steam keeps for it with the one here, with no other question. "No son míos" SHALL give it only what is won while that account is the one in, and share no libreta with it. "Cancelar" and Esc SHALL ask again at the next start. The question SHALL open over the title by itself, take no press for its first 0.8 seconds, and never show during a run, in a lobby or on a first launch before the window of the name has closed. One that something else closed with no answer SHALL come back at the next title. While a question has no answer, an account SHALL get only what is won while it is in; no logro from before, no result of a day that was begun with nobody in and no libreta SHALL go to it. The answer SHALL be changed in the settings (ui-shell "The account in the settings"). The same with exactly 1 player.

#### Scenario: Solo, a brother
- **GIVEN** a computer whose profile has eleven logros of one account, and a brother who signs in to Steam with his own
- **WHEN** he opens the game, answers "No son míos", plays one run and wins "El invento camina"
- **THEN** his account has that one and none of the eleven, and he is not asked again

#### Scenario: Solo, the same person twice
- **GIVEN** a player who opened a second account
- **WHEN** they answer "Son míos"
- **THEN** that account gets everything, what that account's libreta held is joined with the one here, and neither account is asked again

#### Scenario: Solo, no answer
- **GIVEN** the question on the title
- **WHEN** the player presses Esc, and plays a run that wins one logro
- **THEN** that account gets that one and nothing from before, and the next start asks again

#### Scenario: Solo, the first account and a libreta it does not know
- **GIVEN** a player with 6 runs of v1 on a computer that no account has seen, whose Steam account keeps a libreta with 14 others
- **WHEN** they open the Steam copy
- **THEN** one question is asked, about the two libretas, and no logro goes to Steam before it is answered
