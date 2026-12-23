## ADDED Requirements

### Requirement: The big thing, sold
When Felo's thing is given to anybody, Ramón included, the host SHALL mark the run with who took it (`tareco:vendido:<npc>`), as the payment is made and before any peer is told. The mark is kept with a run that is put down, and cleared only where the thing's other marks are, as Felo lays it on an island 1. In every ending, whether the party landed or not, a marked run's credits SHALL have that person's line (`lines.md`), by an ending role of theirs on the run's flags. A run has at most one line about the thing: a sold one was not landed with. Who ordered it SHALL not be one of the things a run number brings ("The book of what came out"), so no run is chosen for it. With exactly 1 player, offline, the same.

#### Scenario: Solo, sold and landed
- **GIVEN** one offline player who gave the mattress to El Loco and lands
- **WHEN** the ending plays
- **THEN** its credits say "El Loco le puso una antena a lo que le diste. Ahora coge dos emisoras: la de siempre y la de Felo, que acaba de cerrar.", and nothing of a mattress in the living room

#### Scenario: Solo, sold and caught
- **GIVEN** one offline player who gave the bike to Ramón and is sent back for good on island 5
- **WHEN** the ending plays
- **THEN** its credits have Ramón's line about the octopus

#### Scenario: Solo, begun again
- **GIVEN** one offline player who gave the chair to the balseros of island 2 and is caught there and taken back to island 1
- **WHEN** the island begins again, and they land in the end with the new chair
- **THEN** the credits have the chair's line and not the balseros'

#### Scenario: Solo, put down after the sale
- **GIVEN** one offline player who gave the toilet to Tito, put the run down on that island and goes on with it
- **WHEN** they land
- **THEN** the credits have Tito's line
