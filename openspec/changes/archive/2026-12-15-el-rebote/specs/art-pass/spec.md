## ADDED Requirements

### Requirement: The drawn body squashes and stretches
A player's drawn body SHALL squash on a hit, dip when an item it took reaches its hands, stretch when it sets off, settle when it stops and nod when thirst or hunger jumps up, each settling in about a quarter of a second about its feet line; a body standing still SHALL breathe one pixel, stepped. A body that swims, dives, lies, falls or is dragged SHALL be drawn at its own size. None of it changes the simulation.

#### Scenario: A crab's pinch
- **WHEN** a standing player loses 5 health
- **THEN** the drawn body is squashed with its feet on their line, and back to its size within half a second

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a coconut from the ground
- **THEN** the body dips as the coconut reaches the hands

### Requirement: A creature anticipates and recoils
A creature's drawn sprite SHALL crouch as its windup grows, stretch when a windup from halfway or more is released, and squash when it is struck, about its feet line, on every peer from the synced windup and hit count.

#### Scenario: A crab's bite
- **WHEN** a raid crab's windup reaches 0.9 and then the bite goes
- **THEN** it is drawn crouched, then stretched, then at its own size
