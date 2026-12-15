## ADDED Requirements

### Requirement: A chain's beach look
A chain SHALL be able to name the terrain its beach is drawn as (default: beach). The terrain view draws such a chain's beach cells with that terrain's tiles; the simulation, the island text and the hash keep beach. The rocky key's beach is drawn as shingle. With exactly 1 player nothing differs.

#### Scenario: A stony beach that is still a beach
- **GIVEN** island 4 of `rock_colony` shown for a 1-player run, offline
- **WHEN** its landing cell is drawn and read
- **THEN** the cell is drawn with the shingle tiles, and the terrain under it is beach

### Requirement: Plain kin
Plain terrains SHALL be able to share a kin: on the plain layer a corner counts as whole when its four cells are the cell's own terrain or of its kin, so kin meet without a sand seam. Rock, shingle and cliff are one kin; every other plain terrain (the mangrove, the hammock, the reef flat, coral) has none and keeps its edges. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: Rock, stones and cliff meet clean
- **GIVEN** a rock cell whose neighbours are cliff and shingle
- **WHEN** its plain-layer corners are read
- **THEN** all four corners are whole, and a hammock cell beside mangrove still has its two corners on the mangrove's side cut
