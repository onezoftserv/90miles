## ADDED Requirements

### Requirement: A nest under water
While the cell of the crab nest is under water, the night raid SHALL NOT start: its delay stands still and goes on when the nest is dry. If the sea covers the nest during the warning, the gathered wave SHALL be gone at once, and the raid warns again from the start 20 s after the nest is dry. If it covers the nest while the wave is out, the wave SHALL be called home, and those with no way home dig in where they stand. A nest the tide can put on dry ground near is moved there and raids as ever. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, no crabs over open water
- **GIVEN** a 1-player run on an island whose land is all under water, at night
- **WHEN** the raid's delay would be over
- **THEN** no raid crab appears and the notice row says nothing of crabs; once the sand is dry again the raid comes

#### Scenario: Solo, the sea covers the warning
- **GIVEN** a 1-player raid whose wave stands at its nest
- **WHEN** the sea covers the nest and all the land
- **THEN** the wave is gone and the warning with it

#### Scenario: Solo, the sea covers the way home
- **GIVEN** a 1-player raid whose wave has left the nest
- **WHEN** the sea covers all the land
- **THEN** no raid crab is left 9 s later
