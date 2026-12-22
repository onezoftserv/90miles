## ADDED Requirements

### Requirement: Changing keys and buttons
The Controles card SHALL offer "Cambiar teclas" on the title and in the run menu: a list of the actions with their key and their gamepad button. Choosing one and pressing another input SHALL change it at once, on this install only, and keep it across launches. Every key the HUD names SHALL be the chosen one. "Restablecer" SHALL bring back the game's own.

#### Scenario: A new key
- **GIVEN** exactly 1 player, offline, in "Cambiar teclas" from the title
- **WHEN** they choose "Interactuar" and press T
- **THEN** T interacts and E no longer does, prompts read "[T]", and it is still so after the game starts again

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client changes a key in the run menu
- **THEN** only the client's own keys change, and the run goes on meanwhile

### Requirement: Every action keeps an input of its own
An input another action uses SHALL be swapped with it. Inputs the menus, the slots and the pause need SHALL be refused, and Esc or Start SHALL give up a change.

#### Scenario: A key in use
- **GIVEN** "Interactuar" on E and "Usar objeto" on F
- **WHEN** the player gives F to "Interactuar"
- **THEN** "Usar objeto" is on E, and the window says they were swapped

#### Scenario: A key the menus need
- **WHEN** the player answers with Enter
- **THEN** nothing changes and the row still waits for a key
