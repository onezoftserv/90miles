## MODIFIED Requirements

### Requirement: B closes the windows of a run
A gamepad's B SHALL close the crafting list, a sign note or found text, a talk, a choice, a trade and every other window of a run that the pause button closes, and a window that names its closing key SHALL name B on a gamepad (a sign note or a found text names interact, which closes it too). That press SHALL NOT crouch or dive. If the player gave B to interact, B chooses and Start closes, and a window that names its closing key names Start. Solo the same.

#### Scenario: The crafting list
- **GIVEN** a solo player on a gamepad with the crafting list open
- **WHEN** they press B and hold it
- **THEN** the list closes, the run menu does not open and the player stays standing; after letting go, the next press of B crouches

#### Scenario: A client's window
- **GIVEN** a host and a client, the client talking to an NPC with a gamepad
- **WHEN** the client presses B
- **THEN** the talk closes on their screen, and the host sees no crouch

#### Scenario: Solo, B given to interact
- **GIVEN** a solo player on a gamepad who gave B to interact
- **WHEN** a choice opens
- **THEN** its foot names B to choose and Start to close
