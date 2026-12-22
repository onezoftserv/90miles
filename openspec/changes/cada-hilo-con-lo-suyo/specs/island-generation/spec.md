## MODIFIED Requirements

### Requirement: The next island is ready before the travel
The game SHALL start generating the island the party will sail to next as soon as the party is on the island before it, away from the frame the players are in, and the island it makes SHALL be the same island, hash for hash, as one generated at the travel. Making it ahead SHALL read and fill its own copy of the content catalog, never the game's.

#### Scenario: A late reef
- **WHEN** the party lands on island 4 of a run
- **THEN** island 5 starts generating at once, and the travel to it later does not freeze the game for its generation

#### Scenario: Same island
- **WHEN** an island is made ahead of time and the same island is generated at the travel with the same run seed and index
- **THEN** both have the same hash and layout text

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the next island is made ahead of time the same way

#### Scenario: The game's catalog is left alone
- **GIVEN** one player offline
- **WHEN** an island with standing POIs is made ahead of time
- **THEN** the game's catalog holds no entry it did not hold before
