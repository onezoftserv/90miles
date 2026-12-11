# Spec Delta

## ADDED Requirements

### Requirement: Struck
A creature whose data has health SHALL lose health when the host lands a player's hit on it, and every peer SHALL see it flash white. A struck creature that lives SHALL react through its brain: one that chases turns on its attacker and calls its kind, a gull flies off, a sleeper wakes. At no health left it SHALL die: its loot and anything it stole land where it stood, the run counts the kill, every peer sees a puff, and it is removed on every peer. It never dies twice. People and creatures with no health SHALL never be struck. Solo: one offline player's hit follows the same rules.

#### Scenario: A struck crab calls its kind
- **GIVEN** two land crabs near a lone player
- **WHEN** the player strikes one and it lives
- **THEN** both crabs chase that player

#### Scenario: A kill drops the meat
- **GIVEN** a lone player with a knife next to a land crab that has not seen them
- **WHEN** the player swings
- **THEN** the crab dies, one raw crab lies where it stood, and the run's record counts one land crab killed

#### Scenario: The guard is not fought
- **GIVEN** a soldier of the shore squad next to a player with a machete
- **WHEN** the player swings
- **THEN** nothing is struck
