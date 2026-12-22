## ADDED Requirements

### Requirement: The patrol plane on every peer
The plane's keeper SHALL stand on every peer at the same path from the same roll. The host SHALL decide when it comes, whom it flies over, what it sees and where the box lies, and SHALL send each pass, the sighting and its going to every client in the run; a joiner during a pass SHALL get it as far along as it is and read no line. Solo: nothing is sent.

#### Scenario: A client in the open
- **GIVEN** a host under a roof and a client standing in the open
- **WHEN** the plane passes over the client
- **THEN** both read that it has seen them, both see the drop, and the same pick-ups lie on both

#### Scenario: A joiner during a pass
- **GIVEN** a pass 5 s along
- **WHEN** a player joins
- **THEN** their plane flies on from there on the same line, and they read nothing
