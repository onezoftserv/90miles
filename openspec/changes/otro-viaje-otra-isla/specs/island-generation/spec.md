## ADDED Requirements

### Requirement: An island kept is the island asked for
An island made ahead or kept in memory SHALL be handed out only for the run seed, stop and journey it was made for. The same holds for exactly 1 player, offline.

#### Scenario: Two journeys, one seed
- **GIVEN** exactly 1 player, offline, and two journeys that may both stop at a reef on island 3
- **WHEN** the reef of one is made and then the other's is asked for with the same seed
- **THEN** each gets its own
