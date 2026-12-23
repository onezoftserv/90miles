## ADDED Requirements

### Requirement: The vote in the libreta
When a vote with hands on both sides closes ("A show of hands at the arrow" of `journey`), the libreta of each player who had a hand up SHALL gain one extra line, shown on the card and kept as every line about somebody met: one for having lost and one for having won (`lines.md`), each once a run. Whoever raised none gets no line. With exactly 1 player there is no vote and no line.

#### Scenario: A permit
- **GIVEN** a party of three whose vote closes two to one
- **WHEN** the libretas are read
- **THEN** the third player's says "Votamos el rumbo a mano alzada. Perdí. Por lo menos me dieron permiso pa' no 'tar de acuerdo." and the other two's that they won, and whose fault it will be

#### Scenario: Solo, nothing to write
- **GIVEN** one offline player who turns the arrow beside El amarillo
- **WHEN** their libreta is read
- **THEN** no line speaks of a vote
