## MODIFIED Requirements

### Requirement: Controles card
A Controles card SHALL list each control with its keyboard key and its gamepad buttons, read from the input map when it opens: moving, running, crouching and diving, interacting, using the item, giving an item (coop-hands), picking an item, the item's card, the crafting list, quick chat, the menu, the map and fullscreen. It opens from the title on paper and from the run menu in the dark run look. Esc, the gamepad back button and "Volver" close it. On the title quick chat and giving an item are marked "(en grupo)", and a solo run leaves both out.

#### Scenario: The card in a solo run
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Interactuar" with "E" and "A", "Menú" with "Esc" and "Start", no quick chat row and no give row, in a dark window inside the 640×360 view

#### Scenario: The give row in co-op
- **GIVEN** a host with a client in a run and the run menu open
- **WHEN** the host picks "Controles"
- **THEN** the card shows "Dar objeto" with "G" and "Y" under "Usar objeto"

#### Scenario: The card follows the bindings
- **GIVEN** the interact action bound to F instead of E
- **WHEN** the card opens from the title
- **THEN** its interact row shows "F"

#### Scenario: Quick chat on the title
- **GIVEN** the title screen
- **WHEN** the card opens
- **THEN** the quick chat row reads "Chat rápido (en grupo)" with "Q" and "RB"

#### Scenario: The map row
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Mapa" with "M" and "Back", under "Menú"

### Requirement: The map key
The map action (M; a gamepad's Back button) SHALL open the run menu straight on the map page, from play or from any view of the menu; with the map page open it SHALL close the menu and let the run go on. Solo: the same, freezing the run while the map shows.

#### Scenario: M opens and closes the map
- **GIVEN** a solo run, offline, with exactly 1 player and no menu open
- **WHEN** the player presses M, then M again
- **THEN** the first press shows the menu on the map page with the run frozen, and the second closes it and the run goes on

#### Scenario: On a gamepad
- **GIVEN** a solo run, offline, with exactly 1 player and no menu open
- **WHEN** the player presses Back, then Back again
- **THEN** the map shows and goes, as with M

## ADDED Requirements

### Requirement: The device in use from the title on
A run's HUD SHALL name the inputs of the device the player used last from its first frame, whichever screen they used it on. The mouse's pointer SHALL hide while a gamepad is in use and show again when the mouse moves or a key or a mouse button is pressed.

#### Scenario: A solo run begun with a gamepad
- **GIVEN** exactly 1 player, offline, on the title
- **WHEN** they press A on "Jugar solo" and the run starts
- **THEN** the first prompt and the item line name gamepad buttons, and no pointer shows
