## MODIFIED Requirements

### Requirement: A taken item flies into the hands
When a player takes an item from the ground, every peer SHALL draw the item's icon flying from where it lay into that player's hands, whole on its way and half its size as they close on it; from further off the flight SHALL take longer, up to 0.45 s, and go higher. The item SHALL be in the bag at once.

#### Scenario: Taking raw crab
- **WHEN** the lone player takes a raw crab from the ground
- **THEN** it is in their bag and its icon flies into their hands and, from beside them, is gone within a quarter second

#### Scenario: Co-op
- **WHEN** the host gives a ground item to a client's player
- **THEN** the client draws the icon flying into that player's hands

#### Scenario: Solo
- **WHEN** one player offline takes an item
- **THEN** the same flight is drawn
