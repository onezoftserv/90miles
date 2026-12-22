## ADDED Requirements

### Requirement: A wait at a set piece on every peer
The host SHALL decide every wait. It SHALL send each peer the choice and the time it is due, and a joiner the same with no line; each peer counts it down from its own copy of the run's clock. One offline player sends nothing.

#### Scenario: A joiner during the wait
- **GIVEN** a client waiting for their turn
- **WHEN** another player joins and the time comes with the client at the well
- **THEN** the joiner had the same due time, and the queue goes on all three screens

#### Scenario: Solo offline
- **GIVEN** one offline player
- **WHEN** they ask who is last
- **THEN** the wait starts and pays with no message sent
