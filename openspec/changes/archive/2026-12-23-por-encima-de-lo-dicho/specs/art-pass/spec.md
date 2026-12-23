## MODIFIED Requirements

### Requirement: The drawn body squashes and stretches
A player's drawn body SHALL squash on a hit, dip when an item it took reaches its hands, stretch when it sets off, settle when it stops and nod when thirst or hunger jumps up, each settling in about a quarter of a second about its feet line; a body standing still SHALL breathe one pixel, stepped. A body that swims, dives, lies, falls or is dragged SHALL be drawn at its own size. However long a frame takes, the body SHALL settle as it does at 60 frames a second. None of it changes the simulation.

#### Scenario: A crab's pinch
- **WHEN** a standing player loses 5 health
- **THEN** the drawn body is squashed with its feet on their line, and back to its size within half a second

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a coconut from the ground
- **THEN** the body dips as the coconut reaches the hands

#### Scenario: A slow machine
- **GIVEN** a solo player on a machine that draws 4 frames a second
- **WHEN** they walk, stop and are hit
- **THEN** their body is drawn all the time, no shorter or taller than the squash allows, and settles
