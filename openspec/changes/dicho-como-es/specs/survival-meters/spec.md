## ADDED Requirements

### Requirement: The hour a bed lets go
The line a player reads while they lie in a bed SHALL name the hour at which the bed lets them go, and SHALL say that it is tomorrow's ("Te levantas mañana a las 22:30" / "You get up tomorrow at 22:30") for as long as that hour is not of the island's present day. Once the day has turned it SHALL say the hour alone. Worked out on each player's own screen from the clock; the same with exactly 1 player, offline.

#### Scenario: Solo, to bed late at night
- **GIVEN** one offline player who lay down in the family's bed at 22:30
- **WHEN** the clock reads 22:57
- **THEN** the line says they get up tomorrow at 22:30

#### Scenario: Solo, the next morning in the same bed
- **GIVEN** that player still asleep
- **WHEN** the day has turned
- **THEN** the line says they get up at 22:30
