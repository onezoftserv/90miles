## ADDED Requirements

### Requirement: A lamp aboard a ship
Generator data SHALL be able to name the spot of its POI's ship it stands on; empty, it stands on the POI's own cell. It SHALL also say whether it draws a lamp of its own. The content check reports a spot the ship's plan lacks. Solo: the same.

#### Scenario: A spot that is not there
- **GIVEN** a hull POI whose generator names a spot the plan lacks
- **WHEN** the content check runs
- **THEN** it reports the POI and the spot
