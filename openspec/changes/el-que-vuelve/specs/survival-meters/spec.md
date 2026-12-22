## MODIFIED Requirements

### Requirement: Luto
When a player dies, the host SHALL apply the ally's-death morale change to every player still alive and each of them SHALL carry that death, marked with the number of the island the party was on (the island left, for a death during a crossing). A player's morale ceiling is 100 less 15 for each death carried, and never less than 55; morale SHALL never rise above the ceiling, and lowering the ceiling takes morale down to it at once. The ceiling reaches every peer. A dead player carries nothing. When a dead teammate comes back (coop-networking "A dead friend comes back once"), each living player puts down one death of the island the party leaves, and the ceiling rises with it. The game never shows how many deaths a player carries. Luto needs a teammate: with exactly 1 player nobody else can die, so a solo player never carries it (see "The rite" for what solo has instead).

#### Scenario: A teammate dies
- **GIVEN** three players on island 2, one of them with morale 60
- **WHEN** one of the others dies
- **THEN** each survivor's ceiling is 85, the one with 60 has 30, and the dead player's ceiling is still 100

#### Scenario: The ceiling holds
- **GIVEN** a player whose ceiling is 85 with morale 85
- **WHEN** they gain 50 morale, then lose 40
- **THEN** morale is 85, then 45

#### Scenario: A second death weighs more, to a limit
- **GIVEN** a player carrying one death
- **WHEN** a second teammate dies
- **THEN** their ceiling is 70; carrying any number, it is never under 55

#### Scenario: A solo player carries nothing
- **GIVEN** one offline player on island 3
- **WHEN** they play the island through
- **THEN** their ceiling is 100 throughout and nothing was sent

#### Scenario: The teammate is back
- **GIVEN** a player carrying the death of a teammate who died on this island
- **WHEN** the party lands on the next one and the teammate comes back
- **THEN** the player's ceiling is 100 again
