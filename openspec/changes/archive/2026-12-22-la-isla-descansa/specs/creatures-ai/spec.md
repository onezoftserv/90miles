## ADDED Requirements

### Requirement: An empty island rests
While every living player is at sea or waiting past a crossing, the host SHALL stop the creatures of the island left behind, except the patrol's. They SHALL go on from where they stopped as soon as a living player is on the island. A crossing's own creatures SHALL never stop.

#### Scenario: One offline player sails
- **GIVEN** one offline player and a hutía on the island
- **WHEN** the player's raft leaves
- **THEN** the hutía stops, and the creatures that swim with the raft go on

#### Scenario: A split party
- **GIVEN** two players, one at sea and one still ashore
- **WHEN** the crossing is under way
- **THEN** the island's creatures go on, and stop only when the second player has left too

#### Scenario: Somebody joins under way
- **GIVEN** an island at rest
- **WHEN** a new player appears on it
- **THEN** its creatures go on
