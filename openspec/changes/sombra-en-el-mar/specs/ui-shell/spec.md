## ADDED Requirements

### Requirement: Heat at sea
On a crossing a player's spoken lines for Calor, a burn and sunstroke SHALL name what a rider can hope for there (land ahead, the shore, an awning on the raft), and SHALL NOT send them to a roof, to a tree's shade or into the water, nor ask for anything of the bag, which cannot be used on a crossing. Ashore the usual lines are said. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, noon in the middle of a crossing
- **GIVEN** exactly 1 offline player on a raft with no awning, at noon
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names land, the shore or an awning, and none that names a roof, a palm or a coconut

#### Scenario: Solo, burnt at sea
- **GIVEN** the same player, with aloe in the bag or without
- **WHEN** the sun burns them
- **THEN** the line speaks of land, where aloe can be put on, and not of the shade
