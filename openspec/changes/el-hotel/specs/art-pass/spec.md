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
The hotel's standing pieces SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the hotel's shell (48×64: two bare concrete-block floors, the lower one roofed over its 3×3 and the upper one open, rebar sticking up and a faded sign board, drawn standing on its roofed floor), the pool (48×32: a cracked tiled rim round green water, a ladder at one corner) and the generator shed (32×32: a rusted generator under a lean-to of sheet metal, drums beside it). The cups of pool water and of boiled water get their own icons (16×16: a tin cup of green water, and one of clear water with two wisps of steam). Their sources are hand-drawn files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The resort stands drawn
- **GIVEN** island 5 of `storm_family` drawing the hotel, for a 1-player run
- **WHEN** it is drawn
- **THEN** the hotel's shell is drawn over its roofed cells and the pool and the generator shed at their cells, each in master palette colours
