## ADDED Requirements

### Requirement: Floats of two bodies side by side
When the lines floating over one body would be drawn on those over another, the lines of the later of the two in the session's order SHALL go up together until every line has a row of its own (9 px), for as long as they overlap. Lines that do not touch do not move. With exactly 1 player nothing changes.

#### Scenario: A wave over two riders
- **GIVEN** two players 12 px apart
- **WHEN** both lose 9 energy at once
- **THEN** both "-9 Energía" can be read, one row over the other, until they fade

#### Scenario: Alone
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** a line floats over them
- **THEN** it rises from right over their head
