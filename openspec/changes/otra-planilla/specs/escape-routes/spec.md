## MODIFIED Requirements

### Requirement: Almendrón capture
When a party that used the almendrón (`almendron_a_bordo` set, `almendron_hundido` not yet) is captured and persuasion fails, `la_captura` SHALL play the car variant and set `almendron_hundido`, and the chain rows that offer the almendrón SHALL require `almendron_hundido` unset. The guardacostas-stealth Capture outcome is not changed: the previous island still regenerates from the run seed.

#### Scenario: Solo captured after using the car
- GIVEN a 1-player run that crossed in the almendrón from `coast_village` and is captured on the next island with persuasion failing
- WHEN `coast_village` is regenerated from the run seed
- THEN `almendron_hundido` is set, the island offers no almendrón route, and the raft is still offered

#### Scenario: Solo, captured again on a raft
- GIVEN a 1-player run whose almendrón was sunk by a capture
- WHEN the player crosses on the raft and is captured again with persuasion failing
- THEN they are sent back as without a car, and nobody speaks of it again
