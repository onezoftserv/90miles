## ADDED Requirements

### Requirement: A gamepad's buttons by its maker's names
Every gamepad button the game names SHALL read as the gamepad used last prints it: Xbox names, PlayStation shapes and names, or Nintendo names, told by the gamepad itself; any other gamepad reads as Xbox. "Cambiar teclas" SHALL let the player pick one of the three instead, kept across launches. The place of each action on the gamepad does not change. Solo the same.

#### Scenario: A PlayStation gamepad
- **GIVEN** a solo player whose last press was on a PlayStation gamepad
- **WHEN** they stand by a coconut with a rain cup selected
- **THEN** the prompt reads "[✕] Recoger Coco" and the item's line shows "[□]"

#### Scenario: A gamepad that passes for another
- **GIVEN** a solo player whose PlayStation gamepad reaches the game as an Xbox one
- **WHEN** they pick "PlayStation" in "Cambiar teclas"
- **THEN** every button is named so at once, and still is after the game starts again

### Requirement: B closes the windows of a run
A gamepad's B SHALL close the crafting list, a sign note or found text, a talk, a choice, a trade and every other window of a run that the pause button closes, and a window that names its closing key SHALL name B on a gamepad. That press SHALL NOT crouch or dive. If the player gave B to interact, B chooses and Start closes. Solo the same.

#### Scenario: The crafting list
- **GIVEN** a solo player on a gamepad with the crafting list open
- **WHEN** they press B and hold it
- **THEN** the list closes, the run menu does not open and the player stays standing; after letting go, the next press of B crouches

#### Scenario: A client's window
- **GIVEN** a host and a client, the client talking to an NPC with a gamepad
- **WHEN** the client presses B
- **THEN** the talk closes on their screen, and the host sees no crouch

### Requirement: Crouch on a trigger
On a gamepad the left trigger SHALL crouch and dive while held, as B does, so interact and use can be pressed meanwhile.

#### Scenario: Picking up while hidden
- **GIVEN** a solo player crouched in the brush with the left trigger held
- **WHEN** they press A beside a coconut
- **THEN** they pick it up without standing
