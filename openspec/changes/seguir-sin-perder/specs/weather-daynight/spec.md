## ADDED Requirements

### Requirement: Going on is not a restart
Going on with a kept run SHALL not be a restart of the island. A squall SHALL come when it was due: the pressure behind it is kept with the run. A hurricane warned or blowing SHALL keep the time it had left, and one that has passed SHALL not come again. The same holds with exactly 1 player, offline.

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
