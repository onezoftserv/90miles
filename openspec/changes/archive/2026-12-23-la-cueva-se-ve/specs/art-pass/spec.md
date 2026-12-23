## ADDED Requirements

### Requirement: The reef's cave is seen
On every island of the reef chain that has a cave, the cave SHALL be drawn over its whole shade: a mouth in a heap of rock standing on the back edge of the shade, centred on it, and a floor of damp stone under the three tiles by three. It SHALL block nobody, SHALL turn see-through round whoever stands behind it, and SHALL NOT be drawn over any other shade of the island (the car run aground), nor on an island with no cave. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: The cave of a reef, solo
- **GIVEN** 1 player, offline, on a reef at island 4 that has a cave
- **WHEN** the island is built
- **THEN** one cave stands centred on the back edge of the shade, its floor lies under all nine shaded cells, and the player can stand on each of them

#### Scenario: Other shade
- **GIVEN** a reef where the car lies aground as well
- **THEN** the cave is drawn once, over the shade on rock, and none over the car

#### Scenario: The blue hole
- **GIVEN** the reef's variant with the blue hole, which has no cave
- **THEN** no cave is drawn

### Requirement: Plants keep off the tide's hollow
No plant SHALL be drawn on the cells of a cave's inner chamber or of its tide mark, and no tall one whose crown would hang over them.

#### Scenario: A tree beside the hollow, solo
- **GIVEN** 1 player, offline, on a reef with a cave
- **WHEN** the island is drawn
- **THEN** nothing grows on the chamber's cells, and no tall plant stands within the rows and columns its crown covers
