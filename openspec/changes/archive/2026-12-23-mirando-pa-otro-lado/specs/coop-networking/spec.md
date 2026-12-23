## MODIFIED Requirements

### Requirement: A solo run waits for its player
When the game's window loses the focus, or a gamepad is unplugged, a solo run that is going SHALL open its menu, which stops the simulation, and SHALL go on only when the player closes the menu. A co-op run, or a host alone, SHALL never stop or open a menu for this. A solo run that finishes loading after its player has left the game's window for another, and has not come back, SHALL begin with its menu open and stopped, as one the player leaves does, and its map, its day and its miles SHALL be its own from then on. A game that has not had the focus since it opened SHALL begin its runs going.

#### Scenario: Another window in front
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player switches to another window and comes back
- **THEN** the menu shows "Pausa", nothing moved meanwhile, and "Seguir" goes on

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client's window loses the focus
- **THEN** no menu opens on either side and the run goes on

#### Scenario: Away while the run loads
- **GIVEN** a solo player who asks to go on with a run and goes to another window while it loads
- **WHEN** the run is there
- **THEN** its menu is open, its clock stands still, its map has the island they stand on, the HUD behind reads its own day and miles, and it goes on when they press "Seguir"
