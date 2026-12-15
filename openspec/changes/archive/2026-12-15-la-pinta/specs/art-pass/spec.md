## ADDED Requirements

### Requirement: A picked look
A player with a picked look SHALL be drawn on every peer with that body, skin and hair, keeping the seat's outfit and clothing colour; a player without one is drawn in the seat's look. The host SHALL refuse a look off the lists (a companion's head, the olive cap, a skin row that doesn't exist) and draw the seat's look instead. Drawing only.

#### Scenario: Every peer draws the same look
- **GIVEN** a host and a client who picked looks in the lobby
- **WHEN** the run starts
- **THEN** both peers draw each player in their picked look

#### Scenario: A look off the lists
- **GIVEN** a join request whose look names a companion's head
- **WHEN** the host spawns the player
- **THEN** the player is drawn in the seat's look
