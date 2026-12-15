## ADDED Requirements

### Requirement: Set pieces on every peer
The host SHALL decide every set piece: a client's pick is an ask the host checks (the player can act, stands within 3 tiles of the site, the piece is open, the choice's needs hold for them with the players within the piece's party radius of them who could lend a hand, alive, standing and not captive, as the party) and applies once; anything else changes nothing and is not answered. Once a choice is taken, every peer SHALL show the piece closed and drawn as that choice left it, with its line, and a client that joins or rejoins while the island stands SHALL get the piece's state once the world state that loads its island has gone to it, drawn the same, with no line. Run flags carry the taken choice to later visits. One player offline: nothing is sent.

#### Scenario: A client's pick
- **GIVEN** a host and a client at the living-room raft, the client's player at the door
- **WHEN** the client picks *Desarmarla*
- **THEN** the host lays the parts once, and both peers show the piece closed and read its line

#### Scenario: Two asks at once
- **GIVEN** a host and a client at the door
- **WHEN** both pick a choice in the same frame
- **THEN** only the first the host takes applies, and the second changes nothing

#### Scenario: A joiner sees the fallen wall
- **GIVEN** a host whose party knocked the living-room raft's wall down
- **WHEN** a client joins the run on the village
- **THEN** its house is drawn with the wall down, the piece is closed there, and it read no line

#### Scenario: Out of reach
- **GIVEN** a client's player 4 tiles from the door
- **WHEN** it asks for a choice
- **THEN** the host applies nothing and the piece stays open
