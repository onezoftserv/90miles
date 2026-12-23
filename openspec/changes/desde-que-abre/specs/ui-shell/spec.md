## ADDED Requirements

### Requirement: The game's own pointer
The mouse's pointer SHALL be drawn in the master palette at the whole number the window draws the 640×360 view at, and drawn again when that number changes: an arrow, a glove that points over a button, a slider, an inventory slot or a crafting row that a click works on, and a bar over a text field. Over a button that is off it SHALL be the arrow. During a run it SHALL go once the mouse has rested 3 s over nothing that a click presses, and come back as the mouse moves or clicks; in the menus it stays. It changes nothing but what is seen. The same with exactly 1 player, offline.

#### Scenario: Alone on the title
- **GIVEN** exactly 1 player, offline, in a 1920×1080 window
- **WHEN** they move the mouse over "Jugar solo"
- **THEN** the pointer is the glove, three screen pixels to each of its own

#### Scenario: Walking with the keys
- **GIVEN** exactly 1 player, offline, in a run, with the mouse left still over the sand
- **WHEN** three seconds pass
- **THEN** the pointer is gone, and it is back as soon as the mouse moves

### Requirement: The picture the program opens on
While it loads, the program SHALL show the title's own picture with the logo and no other word, enlarged without blurring, so that the title comes up over the same picture.

#### Scenario: Opening the game
- **WHEN** a player opens the program
- **THEN** they see the sundown and "90 Millas" from the first moment, and then the title's buttons over it

## MODIFIED Requirements

### Requirement: The device in use from the title on
A run's HUD SHALL name the inputs of the device the player used last from its first frame, whichever screen they used it on. The mouse's pointer SHALL hide while a gamepad is in use and show again when the mouse moves or a mouse button is pressed; a key brings it back too, unless it has rested away in a run ("The game's own pointer").

#### Scenario: A solo run begun with a gamepad
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** they press A on "Jugar solo" and the run starts
- **THEN** the first prompt and the item line name gamepad buttons, and no pointer shows
