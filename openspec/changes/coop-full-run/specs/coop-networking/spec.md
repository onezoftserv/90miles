## ADDED Requirements

### Requirement: A frozen peer is not a lost peer
A connection SHALL be dropped only after at least 15 seconds without an answer, on both the host's end and the client's.

#### Scenario: A few seconds' freeze
- **WHEN** the host's game freezes for 7 seconds and then runs again
- **THEN** the client is still in the run and nobody sees the host-lost screen

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** there is no connection and nothing changes
