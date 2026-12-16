## ADDED Requirements

### Requirement: The dominoes' icon
The dominoes SHALL have their own hand-drawn 16×16 icon in the master palette: a small open wooden box with two ivory tiles standing up in it, their pips dark and a grey line across each tile's middle, no lettering, no logo and no brand, with a silhouette no other item's icon shares. A seated player is marked on every peer by the rest's mark in the table's own text. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: The box's icon
- **GIVEN** the item icons
- **WHEN** the dominoes' icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo, the table's mark
- **GIVEN** one offline player at the dominoes table with a companion
- **WHEN** their body is drawn
- **THEN** the mark over it reads the table's text, not the sleeper's
