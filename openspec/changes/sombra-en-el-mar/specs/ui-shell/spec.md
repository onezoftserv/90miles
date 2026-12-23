## ADDED Requirements

### Requirement: Heat at sea
On a crossing a player's spoken lines for Calor, a burn and sunstroke SHALL name what a rider can have there (a coconut, aloe, land ahead, an awning on the raft), and SHALL NOT send them to a roof, to a tree's shade or into the water. Ashore the usual lines are said. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, noon in the middle of a crossing
- **GIVEN** exactly 1 offline player on a raft with no awning, at noon
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names a coconut, and none that names a roof or a palm

#### Scenario: Solo, burnt at sea
- **GIVEN** the same player with no aloe in the bag
- **WHEN** the sun burns them
- **THEN** the line names aloe, and not the shade
