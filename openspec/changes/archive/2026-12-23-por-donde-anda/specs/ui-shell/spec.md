## ADDED Requirements

### Requirement: Whose arrow it is
While two or more living teammates are on the local player's island, the pointer of each one who is out of view and on their feet SHALL carry the start of their name (8 glyphs at most, data) beside it, in the colour of their square in the crew list lightened to read over the ground; where that would touch a HUD window, an arrow or another name it carries the first letter instead, and where that would too, nothing. Every arrow is placed before any name. With one teammate the pointer carries no name while they stand. With exactly 1 player, offline, nothing is drawn.

#### Scenario: Three friends the same way
- **GIVEN** four players on one island and three of them far to the east of the host's view
- **WHEN** the host's HUD refreshes
- **THEN** three arrows show on the east side, each with its own friend's name in that friend's colour, and no name or arrow touches another

#### Scenario: Two players
- **GIVEN** a host and one client on the island, the client out of view and standing
- **WHEN** the host's HUD refreshes
- **THEN** the arrow has no name

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** the raft site is out of view
- **THEN** only the raft's arrow shows, with no name
