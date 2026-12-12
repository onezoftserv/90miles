## ADDED Requirements

### Requirement: The tide band is drawn as the island's ground
The cells the tide uncovers SHALL be drawn by the island's own terrain art: as beach, with the island's shore foam where they meet water, while the tide is low, and as shallows while it is high. The island's ground SHALL be drawn again at each turn of the tide on every peer. Nothing but small wet marks is drawn over the band by the tide itself. Drawing changes nothing in the simulation.

#### Scenario: One player at low tide
- **GIVEN** one player offline on the sandbar at high tide
- **WHEN** the tide turns low
- **THEN** every cell of the band has a sand tile in the island's terrain view
- **AND** no flat square is drawn over the water

#### Scenario: The flood
- **GIVEN** the band drawn as sand at low tide
- **WHEN** the tide turns high
- **THEN** the band is drawn as it was before the ebb
