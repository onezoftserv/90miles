## ADDED Requirements

### Requirement: The hour a bed lets go
The line a player reads while they lie in a bed SHALL name the hour at which the bed lets them go, and SHALL say that it is tomorrow's ("Te levantas mañana a las 22:30" / "You get up tomorrow at 22:30") until midnight. Once midnight has passed it SHALL say the hour alone. In co-op it is read once everybody on the island lies down (ui-shell "Eyes close together"). Each player's own screen works it out; the same with exactly 1 player, offline.

#### Scenario: Solo, to bed late at night
- **GIVEN** one offline player who lay down in the family's bed at 22:30
- **WHEN** the clock reads 22:57
- **THEN** the line says they get up tomorrow at 22:30

#### Scenario: Solo, after midnight in the same bed
- **GIVEN** that player still asleep
- **WHEN** midnight has passed
- **THEN** the line says they get up at 22:30

#### Scenario: Solo, to bed before dawn
- **GIVEN** one offline player who lay down in the family's bed at 05:30
- **WHEN** the clock reads 06:05
- **THEN** the line says they get up tomorrow at 05:30
