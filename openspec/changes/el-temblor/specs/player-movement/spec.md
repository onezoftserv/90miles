## ADDED Requirements

### Requirement: The camera shakes on a big hit
The local player's camera SHALL shake when their health drops by 12 or more at once, harder the bigger the hit, settle within half a second at full shake, and stay still with "Reducir destellos" on.

#### Scenario: A shark's strike
- **WHEN** the local player loses 25 health at once
- **THEN** the camera shakes and settles

#### Scenario: A small hit
- **WHEN** the local player loses 4 health
- **THEN** the camera does not shake

#### Scenario: Solo
- **WHEN** one player offline is struck by a shark
- **THEN** their camera shakes
