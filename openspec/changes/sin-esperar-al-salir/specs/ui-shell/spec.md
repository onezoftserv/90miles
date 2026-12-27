## MODIFIED Requirements

### Requirement: Nothing else waits for a kept run's island
A new run, a join, leaving the lobby and the end of another run SHALL NOT wait for any island that is still being made: not a kept run's, and not the next one of the run that is left. Closing the game SHALL stop them at the end of the try under way and keep nothing of them.

#### Scenario: A new run instead
- **WHEN** the player alone starts a new run while the kept one's island is still being made
- **THEN** the new run begins at once

#### Scenario: Closed meanwhile
- **WHEN** the game is closed while the island is being made
- **THEN** it closes, and no thread is left behind

#### Scenario: Left right after a landing
- **WHEN** the player alone leaves a run while its next island is still being made
- **THEN** the title is there at once, and a new run, or the same one gone on with, can begin at once

#### Scenario: The lobby of a kept co-op run
- **WHEN** its host opens its lobby and leaves it while its island is still being made
- **THEN** the title is there at once
