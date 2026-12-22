# ui-shell

## MODIFIED Requirements

### Requirement: The map page reads and changes nothing
The map page SHALL be read-only and local: it reads what this peer holds, sends nothing, changes nothing of the run, and follows the run while open (a co-op run goes on under the menu). Esc, the gamepad back button and "Volver" close it: opened from the menu, it returns to the menu with "Mapa" focused; opened from play by its own action, it returns to play. Solo: the same with one offline player.

#### Scenario: Back to the menu
- **GIVEN** a solo run with the map opened from the menu
- **WHEN** the player presses Esc
- **THEN** the page closes and the menu shows with "Mapa" focused

#### Scenario: Back to play
- **GIVEN** a solo run, offline, with exactly 1 player and the map opened with Back on a gamepad
- **WHEN** the player presses B
- **THEN** the map and the menu are gone, the run goes on and the player does not crouch

## ADDED Requirements

### Requirement: The title keeps its place
Closing a page opened from the title ("Ajustes", "Créditos", "Controles", "Recuerdos") SHALL return to the title with the button that opened it focused. The same offline, with 1 player.

#### Scenario: By gamepad
- **GIVEN** the title, offline, with exactly 1 player on a gamepad
- **WHEN** they open "Ajustes" with A and close it with B
- **THEN** the title shows with "Ajustes" focused, and another A opens it again
