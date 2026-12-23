## ADDED Requirements

### Requirement: The title's picture
Behind the title and every menu before a run the game SHALL draw Havana at sundown from the water: a sky with stars above and the sun half under the horizon, a bank of cloud that drifts across it and wraps with no seam, the shore left behind with its buildings and its castle's light, and a moving sea with the sun's road on it. The title and the other menus SHALL share one picture. Every colour is on the master palette, every pixel is a whole one of the 640×360 view, and the horizon SHALL stand above the menu and the description, so the sun and the shore are in sight with the menu open. It names no place, brand or person in writing. With exactly 1 player nothing differs.

#### Scenario: A solo player opens the game
- **GIVEN** the title screen
- **WHEN** it is drawn
- **THEN** the shore and the sun stand above the first button and the description's window, and the raft lies on the sun's road

#### Scenario: The same sea behind the lobby
- **GIVEN** the title screen and the backdrop of the other menus
- **WHEN** their materials are read
- **THEN** both are the same one

#### Scenario: The cloud wraps
- **GIVEN** the bank of cloud
- **WHEN** its first and last columns are read
- **THEN** the picture runs on from one to the other
