## ADDED Requirements

### Requirement: A capture told in other words
A capture scene SHALL not repeat itself while it has other words. Entries of one part of a scene with the same priority and the same conditions are ways to say the same, and the host SHALL play the way its player has not heard, in this run or in an earlier one, in the file's order; when all were heard, the one heard longest ago. A run left for later remembers what its captures said. Every peer reads the way the host chose. A profile keeps the lines a capture said as it keeps those of the people ashore. The ways of a part SHALL lead to the same next part and have the same effects, so they never change what a capture takes, gives or decides; the report and how the party was found stay in formal Spanish in all of them. What happens once a run at the most (Marisol's plea, the stolen dinghy, Caridad's letter) and the first meeting have one way. With exactly 1 player, that player is the host's.

#### Scenario: Solo, caught again
- **GIVEN** a solo player captured for the first time on the sandbar and set down there again
- **WHEN** a soldier catches them twice more
- **THEN** the three reports are read in three different ways, and the third capture opens with a line the second did not say

#### Scenario: Solo, the next run
- **GIVEN** a solo player whose last run had one capture that sent them back
- **WHEN** they are captured and sent back in the next run
- **THEN** Rodríguez reads another report and sends them back in other words

#### Scenario: Solo, after a pause
- **GIVEN** a solo player who was captured, left the run for later and went on with it
- **WHEN** they are captured again
- **THEN** the report is read in the second way

#### Scenario: Together, the host's memory
- **GIVEN** a host who heard the first way of the report in an earlier run and a client who never did
- **WHEN** they are captured together
- **THEN** both read the second way at the same time

#### Scenario: Other words, the same outcome
- **GIVEN** a solo player with a lighter whose check fails
- **WHEN** they are sent back with the second or the third way
- **THEN** they lose the lighter and restart the previous island, as with the first
