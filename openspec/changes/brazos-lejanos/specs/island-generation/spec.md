# Spec Delta

## ADDED Requirements

### Requirement: Far arms of the late reefs
Islands 5 and 6 SHALL lay extra hicaco and dry grass on their far half, each cell at least half the walk from the first landing cell to the island's farthest land. These extras SHALL come after the chain's own ambient pick-ups and SHALL never include driftwood, so a reef's raft and mend wood stays as it was. A far entry that cannot lay every unit SHALL lay those that fit rather than fail the island.

#### Scenario: A lone player walks out to the far arm
- **GIVEN** a run with exactly 1 player, offline, landing on island 6
- **WHEN** the island's pick-ups are read
- **THEN** it holds 1 to 4 hicaco, each on the far half of the island by walk from the first landing cell

#### Scenario: The first reef is unchanged
- **GIVEN** island 3 of any run
- **WHEN** its pick-ups are read
- **THEN** it holds no hicaco and the same ambient pick-ups as the reef template
