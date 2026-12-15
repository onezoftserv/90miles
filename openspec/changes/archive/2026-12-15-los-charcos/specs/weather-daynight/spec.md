## ADDED Requirements

### Requirement: Tide pools follow the tide
Each time the tide turns low and no king tide holds the water in, each tide pool not already holding its catch SHALL roll `pool_catch_chance` (0.2) and, on a hit, hold one raw crab to pick up. When the tide turns high, every catch left in a pool SHALL be taken back.

#### Scenario: A lone player at low tide
- **GIVEN** one offline player on the sandbar, and every pool's roll a hit
- **WHEN** the tide turns low
- **THEN** each pool holds one raw crab, and when the tide turns high the ones not picked up are gone

#### Scenario: The king tide
- **GIVEN** a king-tide run's sandbar while the flood is in
- **WHEN** the clock's low tide comes
- **THEN** no pool holds a catch
