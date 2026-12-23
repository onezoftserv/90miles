## ADDED Requirements

### Requirement: Going on with a kept run never stands still
While a run waits to be gone on with, the game SHALL make its islands on a thread from the moment the title shows, and a friend's game from the moment it comes into that run's lobby. "Seguir", and "Empezar viaje" in that lobby, SHALL go on at once when they are made. Otherwise a line SHALL cover the picture until they are, with the game still drawing and nothing pressed meanwhile doing anything.

#### Scenario: Pressed before the island is made
- **WHEN** the player alone picks "Seguir el viaje" for island 4 as soon as the title shows
- **THEN** a line covers the picture, a press does nothing, and then the run goes on at the shore of island 4

#### Scenario: The island is made already
- **WHEN** the player alone picks "Seguir el viaje" some seconds after the title showed
- **THEN** the run is there with no line

#### Scenario: A co-op run kept for later
- **WHEN** its host, alone, picks "Empezar viaje" before the island is made
- **THEN** the line covers the lobby and then the run goes on at that island

#### Scenario: Another screen meanwhile
- **WHEN** an invitation takes the player to another screen while the line is up
- **THEN** the line goes and the kept run does not go on

### Requirement: Nothing else waits for a kept run's island
A new run, a join, leaving the lobby and the end of another run SHALL NOT wait for a kept run's island that is still being made. Closing the game SHALL stop it at the end of the try under way and keep nothing of it.

#### Scenario: A new run instead
- **WHEN** the player alone starts a new run while the kept one's island is still being made
- **THEN** the new run begins at once

#### Scenario: Closed meanwhile
- **WHEN** the game is closed while the island is being made
- **THEN** it closes, and no thread is left behind
