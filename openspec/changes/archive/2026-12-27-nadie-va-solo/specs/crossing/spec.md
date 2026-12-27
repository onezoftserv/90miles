## ADDED Requirements

### Requirement: The castaway rides to land
A castaway pulled aboard SHALL stay with the riders until the crossing ends, and get off where they land. He takes no place of the vessel's capacity and asks for nothing. An encounter SHALL name in its data who rides on, if anybody: the turtle, the dolphins and the other raft name nobody. The same with exactly 1 player, offline.

#### Scenario: Solo, he gets off with the player
- **GIVEN** one offline player who pulled the castaway aboard
- **WHEN** the crossing ends
- **THEN** he rides no more, and until then he did

#### Scenario: Solo, a turtle set free
- **GIVEN** one offline player who freed the tangled turtle
- **WHEN** the crossing goes on
- **THEN** nobody rides with them
