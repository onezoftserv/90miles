## ADDED Requirements

### Requirement: Album kills in co-op
In a co-op run every peer's album SHALL keep the run's kills when the run ends, whoever struck the blow, as the host's does.

#### Scenario: A client's kill
- **WHEN** a client's player kills a land crab in a co-op run and the run ends
- **THEN** the client's album keeps the land crab as killed, as the host's does

#### Scenario: Not counted twice
- **WHEN** the host shows a client a kill
- **THEN** the host's record counts it once and the client's counts it once

#### Scenario: Back in the run
- **WHEN** a client leaves mid-run after two crabs were killed, joins again, and the run ends
- **THEN** its album keeps the land crab as killed

#### Scenario: Solo
- **WHEN** one player plays offline and kills a land crab
- **THEN** the album keeps it as before (the solo player is the host)
