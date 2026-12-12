## ADDED Requirements

### Requirement: Co-op full run
CI SHALL play a whole two-player run with the host and the client as two headless processes connected over the network on one machine, from the lobby to the summary, and SHALL fail when either process logs an error or the two peers disagree about the game state at a checkpoint.

#### Scenario: A whole run agrees
- **WHEN** the co-op full run plays seed 1 through every island and crossing
- **THEN** both processes reach the summary, every checkpoint comparison agrees and both exit 0

#### Scenario: A desync fails the run
- **WHEN** the client shows a creature, pick-up, meter or item different from the host's at a checkpoint
- **THEN** the run prints the difference and exits non-zero

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** this check does not apply; the run bot's whole solo runs cover it
