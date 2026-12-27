## MODIFIED Requirements

### Requirement: The note says what the talk told
When the first talk of a run with a person opens in a state for which their libreta file has a pool of its own (`met_<state>`), the line that their first talk writes SHALL come from that pool, unless the player knows them from an earlier run. Whoever has a line about them already in this run's libreta SHALL get no line of such a pool. Ramón met by his boat SHALL have one, which speaks of him and the boat and not of his son. Solo, offline, the same.

#### Scenario: Solo, met by the boat
- **GIVEN** exactly one player, offline, who never met Ramón and talks to him first by his boat
- **WHEN** the talk is closed
- **THEN** the libreta gains one line, about him and La Esperanza II

#### Scenario: Solo, met by the traps
- **GIVEN** exactly one player, offline, whose first talk with Ramón is on the reef
- **WHEN** the talk is closed
- **THEN** the libreta gains a line of the pool of any first meeting

#### Scenario: Solo, by the boat and then by the traps
- **GIVEN** exactly one player, offline, who met Ramón by his boat on one island and talks to him by his traps on the next
- **WHEN** that talk is closed
- **THEN** the libreta has two lines about him, one of each pool

#### Scenario: Solo, by the traps and then back at the boat
- **GIVEN** exactly one player, offline, who met Ramón by his traps and is taken back to the coast cay by a capture
- **WHEN** they talk to him by his boat
- **THEN** he greets them as somebody he knows, and the libreta gains no line about him
