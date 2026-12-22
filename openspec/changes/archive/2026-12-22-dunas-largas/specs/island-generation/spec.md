## ADDED Requirements

### Requirement: Sandbar dune edge runs long and straight
The sandbar's dune SHALL meet the bay's inner beach in long straight runs joined by 45° diagonals that change one column per row, so the slope pieces of "Land edges" draw each diagonal as one straight line: the west side runs straight down column 25 for rows 26 to 45, and the north-west and south-west sides are 45° diagonals. At most one corner of bare dune keeps a square tile. Reshaping the edge only trades dune and beach: the land, the six palms, the bay tips and every other cell's glyph stay where they were. Exactly 1 player, offline, finds the same sandbar with the new edge.

#### Scenario: The straight west run
- **GIVEN** the sandbar's layout
- **WHEN** rows 26 to 45 are read
- **THEN** column 24 is dune (or a palm in it) and column 25 is beach on every one of them

#### Scenario: No square jogs
- **GIVEN** the built sandbar
- **WHEN** every dune cell on whole sand with no brush on it and a corner mask with one corner of land or one corner of water is checked
- **THEN** at most one of them takes its square tile; every other takes a slope piece

#### Scenario: The same land, solo
- **GIVEN** the sandbar built for one offline player
- **WHEN** its view is drawn
- **THEN** its sand layer has 1,750 cells, its three dune palms still stand in the dune, (45, 20), (46, 20), (45, 51) and (46, 51) are beach, and the dune layer draws at least 110 slope pieces
