## ADDED Requirements

### Requirement: What is left of a pick-up reaches every peer
A pick-up the host lays SHALL carry its count to every client: with its spawn, so a player who joins or rejoins sees what is left rather than what was laid, and on every change the host makes, so a take that leaves some behind (a bag with room for part of it), a creature's theft from the ground and a piece burnt where it lies reach every peer. Clients never change the count themselves; the host stays the authority. With exactly 1 player the pick-up behaves as before: what fits goes in the bag and the rest stays on the ground.

#### Scenario: Solo take that leaves some behind
- **GIVEN** one offline player with room in their bag for one piece of driftwood, beside a pile of 3
- **WHEN** they take from it
- **THEN** they hold the piece and 2 stay on the ground

#### Scenario: A client sees what is left
- **GIVEN** a host and a client, and a pile of 3 driftwood the host laid
- **WHEN** the client's player takes 1 with room for only that one
- **THEN** the client's copy of the pile shows 2 within a few frames

#### Scenario: A joiner sees what is left
- **GIVEN** a host whose pile of 3 cocos is down to 1
- **WHEN** a client joins
- **THEN** the client's copy of the pile shows 1
