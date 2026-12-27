## ADDED Requirements

### Requirement: Land crabs keep out of the water
A land crab SHALL NOT step into water of any kind, shallows included, whatever it is doing, and SHALL leave food that lies there. It SHALL NOT pinch a player who stands in the water, however near. One on a cell the tide has covered SHALL walk to the nearest dry ground before anything else. The ship's rats are not held by this. The same with exactly 1 player, offline.

#### Scenario: Solo, into the water
- **GIVEN** exactly 1 offline player ankle-deep in the first cell of water, and three land crabs on the sand beside them
- **WHEN** 30 s pass
- **THEN** the player has lost no health, and no crab has set foot in the water

#### Scenario: Solo, the tide comes in
- **GIVEN** a land crab on sand that the tide covers
- **WHEN** 3 s pass
- **THEN** it stands on dry sand
