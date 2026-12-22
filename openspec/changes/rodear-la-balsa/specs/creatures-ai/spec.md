## ADDED Requirements

### Requirement: Raid crabs go round what they may not enter
A raid crab SHALL plan its way round beached rafts, lit fires and the lights that hold it, out and home. With no way round it goes up to the edge and holds there. A crab going home that has not moved for 8 s SHALL dig itself in and leave the island where it stands, with what it carries, so that a raid always ends. The rule holds for exactly 1 player.

#### Scenario: Solo raft on the way home
- **GIVEN** a 1-player night, a beached raft on the straight way between a released raid crab and its nest
- **WHEN** the crab marches on the player and is then called home
- **THEN** it reaches the player and later its nest, and never came within 1.25 tiles of the raft

#### Scenario: Solo no way home
- **GIVEN** a 1-player night, a raid crab called home whose nest lies inside a lit fire's light
- **WHEN** it has stood still for 8 s
- **THEN** it leaves the island there and never entered the light
