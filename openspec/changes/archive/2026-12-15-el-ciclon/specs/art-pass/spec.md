## ADDED Requirements

### Requirement: Storm key art
The storm key's standing POIs SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the family's house (48×48: a house of wreck planks and sheet metal with a porch, drawn over its roofed 3×3), the casuarina grove (48×48: three tall, wispy casuarinas leaning west) and the wreck field (48×32: broken planks, a hull rib, a buoy and rope on the sand). Their sources are hand-drawn files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The house stands over its room
- **GIVEN** island 5 of `storm_family` for a 1-player run
- **WHEN** it is drawn
- **THEN** the family's house is drawn over its roofed cells, the grove and the wreck field at their cells, each in master palette colours
