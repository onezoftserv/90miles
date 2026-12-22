## ADDED Requirements

### Requirement: A solo run waits for its player
When the game's window loses the focus, or a gamepad is unplugged, a solo run that is going SHALL open its menu, which stops the simulation, and SHALL go on only when the player closes the menu. A co-op run, or a host alone, SHALL never stop or open a menu for this.

#### Scenario: Another window in front
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player switches to another window and comes back
- **THEN** the menu shows "Pausa", nothing moved meanwhile, and "Seguir" goes on

#### Scenario: Co-op
- **GIVEN** a host with a client in a run
- **WHEN** the client's window loses the focus
- **THEN** no menu opens on either side and the run goes on
