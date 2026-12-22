## MODIFIED Requirements

### Requirement: Controles card
A Controles card SHALL list each control with its keyboard key and its gamepad buttons, read from the input map when it opens: moving, running, crouching and diving, interacting, using the item, giving or setting down an item (coop-hands, suelta-algo), picking an item, the item's card, the crafting list, quick chat, the menu, the map and fullscreen. It opens from the title on paper and from the run menu in the dark run look. Esc, the gamepad back button and "Volver" close it. On the title quick chat is marked "(en grupo)", and a solo run leaves it out.

#### Scenario: The card in a solo run
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Interactuar" with "E" and "A", "Menú" with "Esc" and "Start", "Dar o soltar objeto" with "G" and "Y", no quick chat row, in a dark window inside the 640×360 view

#### Scenario: The give row in co-op
- **GIVEN** a host with a client in a run and the run menu open
- **WHEN** the host picks "Controles"
- **THEN** the card shows "Dar o soltar objeto" with "G" and "Y" under "Usar objeto"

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
