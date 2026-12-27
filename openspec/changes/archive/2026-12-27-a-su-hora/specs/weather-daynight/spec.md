## ADDED Requirements

### Requirement: No clouds on their way under a downpour
The lines of the norte that tell of its clouds SHALL wait while it rains and be said once the rain has stopped, for the level that holds then. The line of the last level, which names no clouds, SHALL NOT wait for it. What still waits when the player leaves the island SHALL go unsaid. Solo, offline, the same.

#### Scenario: Solo, a squall over the first clouds
- **GIVEN** exactly one player, offline, under a squall when the norte's first level is reached
- **WHEN** the rain stops
- **THEN** they tell of the clouds then

#### Scenario: Solo, gone before the rain stops
- **GIVEN** the same player, who sets off under the squall
- **WHEN** the rain stops at sea
- **THEN** nothing is said of the norte's clouds

### Requirement: The guards in the rain send nobody back
What the player says of a squall while the patrol's people are on the island SHALL give no order to wait for them, for the goal may say to set off. The hint of a route that needs the breeze SHALL say to leave while it blows, and never to wait for it, since it is read as the breeze starts. Solo, offline, the same.

#### Scenario: Solo, the goal says to go
- **GIVEN** exactly one player, offline, on a beach with a guard squad ashore and a squall starting
- **WHEN** they say so
- **THEN** no way of the line tells them to let the guards leave first
