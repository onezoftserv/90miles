## MODIFIED Requirements

### Requirement: The dominoes' icon
The dominoes SHALL have their own hand-drawn 16×16 icon in the master palette: a small open wooden box with two ivory tiles standing in it, their pips dark and a grey line across each, no lettering, logo or brand, with a silhouette no other icon shares. Every peer draws one such tile, the four over the five and no letters, over each seated player's head, clear of the hair. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: The box's icon
- **GIVEN** the item icons
- **WHEN** the dominoes' icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo, the table's mark
- **GIVEN** one offline player at the dominoes table with a companion
- **WHEN** their body is drawn
- **THEN** a tile is over its head and no letters, and a sleeper's mark still reads "z z"
