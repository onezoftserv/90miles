## ADDED Requirements

### Requirement: Heat where there is no shade
On an island where no cell gives shade, a player's spoken lines for Calor, a burn and sunstroke SHALL name the water as the way to cool down, and SHALL NOT send them to a roof or to shade. As soon as any cell gives shade the usual lines are said. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo on the last bar at noon
- **GIVEN** exactly 1 offline player on the last bar, which has no roof
- **WHEN** their Calor rises past 50
- **THEN** their character says a line that names the water

#### Scenario: A roof goes up
- **GIVEN** the same player, with a roof now over one cell of the bar
- **WHEN** their Calor rises past 75
- **THEN** one of the usual lines is said

### Requirement: The last tide stays with the bar
The weather window SHALL NOT tell the last tide to a player who has left the island it floods. A teammate still ashore keeps it.

#### Scenario: Solo at sea after the last tide
- **GIVEN** exactly 1 offline player whose raft the last step has carried off
- **WHEN** the crossing goes on
- **THEN** the weather window does not say that the bar is gone
