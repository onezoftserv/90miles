## ADDED Requirements

### Requirement: A landing reads its island once
An island whose preparation has finished SHALL be landed on with the reading made then, given to one island only and only for the layout it was read from; any other island SHALL be read once, when first asked for. Creature rules SHALL pick their cells from one reading of the grid, with the same cells in the same order as a scan of the whole grid, so a seed plays out the same.

#### Scenario: One offline player lands on a prepared island
- **GIVEN** one offline player and the next island prepared while they were on this one
- **WHEN** they land
- **THEN** the island is not read from its rows again, and its creatures and finds are those the seed gives

#### Scenario: The same island made twice
- **GIVEN** a prepared reading already handed to one island
- **WHEN** another island is made from the same layout
- **THEN** it gets a reading of its own, equal to the first
