## ADDED Requirements

### Requirement: The album on the libreta page
The libreta page SHALL list, after the notes, every creature kind that has a sight line: kinds this install has met with their name and line, killed kinds marked, and unmet kinds hidden.

#### Scenario: A kind met
- **WHEN** the libreta page opens and the album has seen the land crab
- **THEN** the land crab's row shows its name and its sight line, and the heading counts 1 of all kinds

#### Scenario: A kind never met
- **WHEN** a kind has never been seen on this install
- **THEN** its row shows neither its name nor its line

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the album shows on the libreta page as above
