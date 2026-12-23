## ADDED Requirements

### Requirement: A real gamepad or keyboard puts the glass's buttons away
On a phone, a press of a real gamepad, or of a key bound to an action while no text field has the focus, SHALL hide the buttons on the glass, give the bag back to the game's own strip, and make every line name that device's buttons. The first finger SHALL bring the buttons back, pressing none of them. A gamepad that disconnects SHALL bring them back too. A drifting stick, a volume key and the phone's own keyboard SHALL change nothing.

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

#### Scenario: A stick that drifts
- **GIVEN** exactly 1 player who left the phone on the title with a gamepad paired
- **WHEN** its stick trembles at rest for three minutes
- **THEN** the phone may put its screen out, as with no gamepad

## MODIFIED Requirements

### Requirement: Words for a phone
On a phone played with fingers no menu line and no HUD line that can be shown SHALL name a key, a keyboard, a gamepad, a mouse or this computer, in Spanish or in English. With a gamepad or keys in hand the lines of play and "Controles" SHALL name theirs. A computer SHALL read the same lines as before.

#### Scenario: Asleep
- **WHEN** a player on a phone sleeps, alone
- **THEN** the line says to tap to get up, and a tap anywhere does it without pressing what is under the finger

#### Scenario: A trade with a gamepad
- **GIVEN** exactly 1 player on a phone with a gamepad in hand
- **WHEN** a trade opens
- **THEN** the line on what is held out names the gamepad's buttons and nothing to tap

### Requirement: The phone shakes
On a phone played with fingers, each sound that shakes a gamepad SHALL shake the phone instead, for no longer than it would shake the gamepad, and a softer one for less time. With a gamepad in hand the gamepad SHALL shake and not the phone, and with keys nothing. The box in Comodidad SHALL turn it off and on for both. A computer SHALL shake only a gamepad in use.

#### Scenario: A blow
- **WHEN** a player on a phone is hit
- **THEN** the phone shakes once, for less than half a second

#### Scenario: Turned off
- **WHEN** the box is not ticked
- **THEN** nothing shakes

### Requirement: A bag for a finger
On a phone played with fingers, the slots of the player's bag SHALL be drawn between the stick and the other thumb's buttons, each as wide as that room allows and at most 34 of the picture's pixels, clear of every button and of the stick, with 12, 14 or 16 slots. On a computer the bag SHALL look and work as before.

#### Scenario: Fourteen slots on a wide phone
- **WHEN** a player alone wears the belt on a 20:9 phone
- **THEN** the fourteen slots are 34 pixels wide, and the weight and the item's line stand beside them
