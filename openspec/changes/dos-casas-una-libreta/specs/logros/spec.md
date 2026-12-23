## MODIFIED Requirements

### Requirement: Another account of the store
The profile SHALL remember, as a short sum that says no name, the accounts whose logros these are. The first account that comes SHALL be remembered without asking, unless the libreta that Steam keeps for it and the one here never met: then "Two libretas that never met" asks, and that answer is this one. When another one is ready at the title, and no other question stands there, the game SHALL ask once, with "Cancelar" and two answers, the focus on the second:

| | Español | English |
| --- | --- | --- |
| Question | ¿Son tuyos también? | Are they yours too? |
| Under it | En esta computadora ya hay recuerdos de otra cuenta de Steam. | This computer already has keepsakes from another Steam account. |
| First answer | Son míos | They're mine |
| Second answer | No son míos | Not mine |

"Son míos" SHALL give that account everything won, then and later, and join the libreta that Steam keeps for it with the one here, with no other question. "No son míos" SHALL give it only what is won while that account is the one in, and share no libreta with it. "Cancelar" and Esc SHALL ask again at the next start. The question SHALL never show during a run, in a lobby or on a first launch. While a question has no answer, no logro from before and no libreta SHALL go to that account. The answer SHALL be changed in the settings (ui-shell "The libreta in the settings"). The same with exactly 1 player.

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
- **WHEN** the player presses Esc
- **THEN** nothing is given, and the next start asks again

#### Scenario: Solo, the first account and a libreta it does not know
- **GIVEN** a player with 6 runs of v1 on a computer that no account has seen, whose Steam account keeps a libreta with 14 others
- **WHEN** they open the Steam copy
- **THEN** one question is asked, about the two libretas, and no logro goes to Steam before it is answered
