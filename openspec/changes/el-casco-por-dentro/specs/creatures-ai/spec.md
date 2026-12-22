## ADDED Requirements

### Requirement: Creatures and bulkheads
A bulkhead cell SHALL be solid on every navigation grid of the island: creatures that walk go round by a door, companions too, and none is ever placed in one. Rotten and sound decks SHALL be ground as rock is, and the engine room deep water joined to the sea. A plate that gives SHALL become shallows on the grids at once. The ship's rats SHALL nest aboard, on the sound decks.

#### Scenario: Round by the door
- **GIVEN** a generated shipwreck reef
- **WHEN** a path on the land grid is asked from the galley to the hold
- **THEN** it exists, passes the passage and holds no bulkhead cell

#### Scenario: Solo meets the rats aboard
- **GIVEN** a 1-player run, offline, on the shipwreck reef, for each of six run seeds
- **WHEN** the island's posts are laid
- **THEN** 3 or 4 rats stand on sound deck, none on a rotten plate, in a wall or in the water
