## ADDED Requirements

### Requirement: The map costs nothing to keep open
The map page SHALL work out the island's drawing only when what the map knows of it changes. A player walking on it, a page of another size or another language SHALL not work it out again. What the page shows SHALL be the same either way.

#### Scenario: A friend walks, two players
- **GIVEN** the host with the map open while a friend walks along the beach
- **WHEN** the friend's pin moves
- **THEN** only the pins are drawn elsewhere, and the island's drawing is the one made before

#### Scenario: More of the island seen, exactly 1 player, offline
- **GIVEN** a solo player's map
- **WHEN** they have seen more of the island
- **THEN** the page shows it
