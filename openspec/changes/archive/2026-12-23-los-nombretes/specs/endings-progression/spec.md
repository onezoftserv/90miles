## ADDED Requirements

### Requirement: A nickname for each player
The run summary SHALL show under each player's fate one nickname with what it is for, unless they were removed from the run. The host counts what each player does and tells every peer, those who join later included; a saved run keeps the counts. Each nickname names one deed and the least of it that is worth telling. The player who went farthest past a mark takes that nickname first, and none goes to two players. A player past no mark gets one of those for nothing in particular, picked by the run's seed. The table is data (`nombretes.tres`), in Spanish and English. It gives no reward. With exactly 1 player it works the same.

#### Scenario: Two friends
- **GIVEN** a run in which Yuni threw 14 things that were caught and 4 more that landed on Papo's head
- **WHEN** it ends
- **THEN** both screens read "Correo Aéreo: lanzó 14 cosas. Aduana investiga." for Yuni and a line that starts "Cabeza Dura: paró 4 cosas con la cabeza." for Papo

#### Scenario: Both did the same
- **GIVEN** one player who threw 30 things and another who threw 6 and gave away 6
- **WHEN** the run ends
- **THEN** the first is "Correo Aéreo" and the second "Manos Llenas"

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, who made 5 catches
- **WHEN** the run ends
- **THEN** their row reads "Terror de la Claria" with the 5
