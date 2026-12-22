## MODIFIED Requirements

### Requirement: The solo run kept in a file
The game SHALL keep the solo run being played in one file beside the profile, at least every 3 seconds of play and at once when health is lost, a last stand begins, the player is caught or an island is reached. The file SHALL go when the run ends or is abandoned. A co-op run has its own file (coop-networking "The party's run kept by its host"). A run that another copy of the game is playing SHALL be neither offered nor written over.

#### Scenario: The program dies
- **GIVEN** a solo run, offline, with exactly 1 player, on its third island
- **WHEN** the program is killed and opened again
- **THEN** the title offers the run, on its third island

#### Scenario: A death
- **GIVEN** a solo run with exactly 1 player
- **WHEN** the player dies
- **THEN** no run is offered on the title
