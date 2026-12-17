## ADDED Requirements

### Requirement: The bale's icon and the owners' look
The bale SHALL have its own hand-drawn 16×16 icon in the master palette with a black outline: a squat bundle in black plastic with grey tape crossing it, a pale wet sheen on its top, no lettering, no logo and a silhouette no other item's icon shares. At sea it floats as every item piece does, its icon cut at its waterline with the ring of foam, bobbing 1 px. The bale's owners SHALL have a look of their own made of the built parts (a man's body, a cap or bare head, clothing colours unlike the run's smugglers'), and their go-fast boat is drawn beached beside them as the smugglers' is, shown and gone with them. No other new picture is made. Drawing never changes the simulation. A solo player sees the same.

#### Scenario: The bale's icon
- **GIVEN** the item icons
- **WHEN** the bale's icon is read
- **THEN** it is 16×16 in the master palette inside the 14×14 box, and no other item's icon has its silhouette

#### Scenario: Solo sees it float
- **GIVEN** one offline player on a crossing whose plan carries the bale
- **WHEN** its beat is on the sea
- **THEN** it is drawn with the bale's icon cut at its waterline and the ring of foam

#### Scenario: Their boat beside them
- **GIVEN** one offline player on an island where the bale's owners stand
- **WHEN** they come ashore at night
- **THEN** their figure shows with the go-fast boat beached beside it, and both are hidden by day
