# Spec Delta

## ADDED Requirements

### Requirement: A shelter drawn per chain variant
The building drawn over an island's roofed shelter cells SHALL be chosen first by the island's chain and variant together, then, if none is named for them, by the island's layout and its chain as before. A variant with no building of its own is drawn as its chain's standard island. A standard island draws exactly what it drew before. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The hotel's island draws the hotel
- **GIVEN** a storm key that drew the hotel, and one that drew the standard
- **WHEN** each is drawn
- **THEN** the first draws the hotel's shell over its roofed cells, and the second draws the family's house

#### Scenario: A variant with no building keeps its chain's
- **GIVEN** a lighthouse key that drew the dark lighthouse
- **WHEN** it is drawn
- **THEN** the keeper's house is drawn over its roofed cells, as on the standard lighthouse

### Requirement: The resort's art
The hotel's shell (48×64, two bare concrete floors, the lower one roofed over its 3×3), the pool (48×32, green water in a cracked tiled rim) and the generator shed (32×32, a rusted generator under a sheet-metal lean-to) SHALL be own-work art in the master palette, rimmed by the structure builder, and the two cups get 16×16 icons. Their hand sources sit in the art fixes folder with licence blocks in both licence files. Drawing only: the simulation reads none of it. Solo: the same.

#### Scenario: The resort stands drawn
- **GIVEN** island 5 of `storm_family` drawing the hotel, for a 1-player run
- **WHEN** it is drawn
- **THEN** the hotel's shell is drawn over its roofed cells and the pool and the generator shed at their cells, each in master palette colours
