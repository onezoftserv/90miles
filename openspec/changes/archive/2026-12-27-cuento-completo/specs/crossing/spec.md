## ADDED Requirements

### Requirement: No bottle before the buoy
The host SHALL remove the bottle of "Bottle with a note" from the plan of a crossing whose next island has no sand to land on, as the final approach's buoy, because its note speaks of a pole planted there. Every other beat SHALL stay where the dice put it. Solo, offline, the same.

#### Scenario: Solo, the buoy ahead
- **GIVEN** exactly one player, offline, whose next island is the buoy, on a seed whose dice put a bottle in the plan
- **WHEN** the crossing starts
- **THEN** its plan holds no bottle

#### Scenario: Solo, the bar ahead
- **GIVEN** the same with the bar as the next island
- **WHEN** the crossing starts
- **THEN** its plan holds the bottle
