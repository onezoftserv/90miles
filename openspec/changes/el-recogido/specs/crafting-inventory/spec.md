## ADDED Requirements

### Requirement: A taken item flies into the hands
When a player takes an item from the ground, every peer SHALL draw the item's icon flying from where it lay into that player's hands and shrinking; the item SHALL be in the bag at once.

#### Scenario: Taking raw crab
- **WHEN** the lone player takes a raw crab from the ground
- **THEN** it is in their bag and its icon flies into their hands and is gone within a quarter second

#### Scenario: Co-op
- **WHEN** the host gives a ground item to a client's player
- **THEN** the client draws the icon flying into that player's hands

#### Scenario: Solo
- **WHEN** one player offline takes an item
- **THEN** the same flight is drawn
