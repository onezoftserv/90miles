## ADDED Requirements

### Requirement: Shade with no roof
A place whose data says that what shades its cells is open to the sky SHALL be shade from the sun and nothing else to a player: whoever stands there is out of the sun, gets wet in the rain, and is not sheltered from the hurricane, from lightning or from what does not follow a player under a roof. The beached almendrón is one. What is placed, laid or dressed by the roofs of an island SHALL read those cells as before, so no island changes. The same with exactly 1 player, offline.

#### Scenario: Solo, by the beached car
- **GIVEN** exactly one offline player at the half-built hotel, standing by the beached almendrón
- **WHEN** the sun is up, then the rain falls, then the hurricane blows
- **THEN** they are out of the sun, then they get wet, then the wind pushes and harms them

#### Scenario: Solo, in the rental shack
- **GIVEN** the same player under the rental shack's roof
- **WHEN** the rain falls and the hurricane blows
- **THEN** they are dry and sheltered
