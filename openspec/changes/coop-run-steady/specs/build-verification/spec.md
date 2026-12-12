## ADDED Requirements

### Requirement: The co-op run waits for what players would wait for
The four-player co-op run SHALL take a sighting route only when its weather holds, waiting out a squall that fell on the island as players would, and SHALL count a difference between the host's and a client's view only when it is still there 2 s later.

#### Scenario: A squall at dawn on the dolphins' island
- **GIVEN** a squall falling on the island where the run follows the dolphins
- **WHEN** the run reaches the dolphins
- **THEN** it waits until the sky is clear, sets the dawn and every player follows the dolphins
