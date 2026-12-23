## ADDED Requirements

### Requirement: Who kept the big thing
Whoever gives Felo's thing to somebody who would take it ("Whoever would take it" of `npcs-dialogue`) SHALL have one extra line in the libreta there and then, that person's (`lines.md`), with the thing's name in it, kept as every line about somebody met and once a run. It is that player's alone. With exactly 1 player, offline, the same.

#### Scenario: Solo, sold to Tito
- **GIVEN** one offline player with the toilet beside Tito
- **WHEN** they give it to him
- **THEN** the card shows "Tito me compró la taza de baño. Lloró él, lloré yo, y los dos creemos que ganamos."

#### Scenario: The friend who only carried
- **GIVEN** two players who carried the bust to Caridad together, and one of them gave it
- **WHEN** the libreta's lines are written
- **THEN** only the one who gave it has the line
