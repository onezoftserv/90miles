## ADDED Requirements

### Requirement: The oficio window's place
The oficio window SHALL show, beside the focused oficio's words, a picture of the place it comes from with the player's own figure standing in it, in the look they picked in "Tu pinta". What the oficio carries and what only it makes SHALL show as their items' pictures beside their lines, and each oficio SHALL stand in the list beside a tool of its trade. A closed oficio SHALL show its place in the dark with nobody in it. The window SHALL keep one size and place whatever oficio is focused, inside the picture, in Spanish and in English. It is the same with exactly 1 player, offline.

#### Scenario: Alone, choosing an oficio
- **GIVEN** exactly 1 player, offline, who picked a woman's look in "Tu pinta"
- **WHEN** they press "Jugar solo" and go down the list
- **THEN** that same figure stands in each oficio's place, the Médico's lines have the aloe, the cloth and the serum beside them, and the window never moves

#### Scenario: A closed oficio
- **GIVEN** an install where no run has landed
- **WHEN** El Recomendado is focused
- **THEN** his place is dark and empty beside the line that says how he opens

### Requirement: The mirror of Tu pinta
"Tu pinta" SHALL show the player's figure walking in a mirror and turning round, so the look is seen from every side; a change turns it to the front. Each row SHALL have an arrow at both ends: a press on the row goes on to the next choice, and a press on its left arrow goes back, with a mouse or a finger; the left and right keys and a gamepad go both ways too. On a phone the mirror SHALL be twice as big and the arrows SHALL be buttons of their own beside the row.

#### Scenario: Going back with the mouse
- **GIVEN** exactly 1 player, offline, with "Tu pinta" open
- **WHEN** they click the hair row and then its left arrow
- **THEN** the first click shows the next hair and the second one the hair they had

#### Scenario: Seen from behind
- **GIVEN** exactly 1 player, offline, with "Tu pinta" open and the figure turned away
- **WHEN** they press the body's row
- **THEN** the figure turns to the front with its new body

#### Scenario: A press let go outside
- **GIVEN** exactly 1 player, offline, who pressed a row's left arrow and let go of the button away from it
- **WHEN** they press Enter on the row
- **THEN** it goes on, not back

#### Scenario: Alone on a phone
- **GIVEN** exactly 1 player on a phone, with "Tu pinta" open
- **WHEN** they tap the arrow at the left of the hair row
- **THEN** the hair before it shows in the mirror, whose figure still stands on its floor
