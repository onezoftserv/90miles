## ADDED Requirements

### Requirement: A real gamepad or keyboard puts the glass's buttons away
On a phone, a press of a real gamepad, or of a key bound to an action while no text field has the focus, SHALL hide the buttons on the glass, give the bag back to the game's own strip, and make every line name that device's buttons. The first finger SHALL bring the buttons back, pressing none of them in play. A gamepad that disconnects SHALL bring them back too. A drifting stick, a volume key and the phone's own keyboard SHALL change nothing.

#### Scenario: Alone with a gamepad
- **GIVEN** exactly 1 player on a phone, with no network, in a run
- **WHEN** they push the stick of a gamepad
- **THEN** they walk, no button is drawn on the glass, and the prompt names the gamepad's button

#### Scenario: Back to the fingers
- **GIVEN** that player
- **WHEN** a finger lands where the hand's button was
- **THEN** the buttons are there again and nothing was pressed, and the next tap presses it

#### Scenario: No battery left
- **WHEN** the gamepad in use disconnects
- **THEN** the buttons are on the glass again

#### Scenario: Writing a name
- **WHEN** a name is written on the phone's own keyboard
- **THEN** the glass stays as it was

#### Scenario: A menu without a finger
- **GIVEN** exactly 1 player on a phone with only a gamepad
- **WHEN** they open the credits
- **THEN** a button has the focus, "Licencias" is reached and opened, and up and down read its text to the end
