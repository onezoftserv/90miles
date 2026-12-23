## ADDED Requirements

### Requirement: What is sent of a player is in the stamp
The stamp two copies compare SHALL include every value the player's scene synchronizes, by its synchronizer, its name, its order and how it is sent, and the form of the steps a client packs. Solo compares nothing.

#### Scenario: A copy from the source meets a build from before a change
- **GIVEN** a build whose player sends its bag with the rest and a source copy whose player sends it apart, with the same messages and content names
- **WHEN** they connect
- **THEN** the client is told that the builds differ, and the host's party never sees it

#### Scenario: Only numbers changed
- **GIVEN** two copies that differ in a creature's health
- **WHEN** they compare stamps
- **THEN** the stamps are the same
