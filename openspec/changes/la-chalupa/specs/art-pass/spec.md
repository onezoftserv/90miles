## ADDED Requirements

### Requirement: The patrol logbook page's icon
The patrol's logbook page SHALL have its own hand-drawn 16×16 icon in the master palette: a torn-out ruled page with a printed form's header band and lines of handwriting, a corner folded, no lettering that reads, no emblem and no real insignia, with a silhouette no other item's icon shares. The guard's dinghy offered as a route draws no carrier of its own (its route is listed in the sighting art as drawn by another look): the squad's beached dinghy is what the players see, and it is no longer drawn on any peer once stolen. Drawing them never changes the simulation. A solo player sees the same.

#### Scenario: The page's icon
- **GIVEN** the item icons
- **WHEN** the logbook page's icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo, one dinghy on the beach
- **GIVEN** one offline player on an island where the guard's dinghy is offered
- **WHEN** the beach is drawn
- **THEN** the squad's beached dinghy is drawn on its landing cell and nothing is drawn at its carrier's cell
