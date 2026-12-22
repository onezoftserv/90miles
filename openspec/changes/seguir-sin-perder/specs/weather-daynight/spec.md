## ADDED Requirements

### Requirement: Going on is not a restart
Going on with a kept run SHALL not be a restart of the island. A squall SHALL come when it was due: the pressure behind it is kept with the run. A hurricane warned or blowing SHALL keep the time it had left, and one that has passed SHALL not come again. A raft or a boat tied down against it SHALL still be tied, and a boat it took SHALL stay gone. The same holds with exactly 1 player, offline.

#### Scenario: A squall about to break
- **GIVEN** a solo player told that water is coming
- **WHEN** they close the game and go on
- **THEN** the squall comes after the same wait

#### Scenario: Five seconds left
- **GIVEN** a solo player on the storm key 5 s before the hurricane comes in
- **WHEN** they close the game and go on
- **THEN** it comes in within 5 s

#### Scenario: Already passed
- **GIVEN** a solo player who lived through the hurricane
- **WHEN** they close the game and go on
- **THEN** no hurricane is warned and the sea is open

#### Scenario: Tied down
- **GIVEN** a solo player on the storm key who tied the raft down, with less left of the warning than the ties stay open
- **WHEN** they close the game and go on
- **THEN** the raft is still tied and stands when the hurricane comes in
- **AND** the ropes it took are neither given back nor asked for again

#### Scenario: The family's boat
- **GIVEN** a solo player on the storm key who tied the family's boat down, or left it loose when the hurricane came in
- **WHEN** they close the game, during the storm or after it, and go on
- **THEN** the tied boat is still tied and carries them once the storm has passed, and the lost one is still gone
